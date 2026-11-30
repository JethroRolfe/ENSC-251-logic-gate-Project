-- File: sequenceCounter_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Functional verification of sequenceCounter.
-- Tests initial value, enable control, loading,
-- value holding, counting from 0 to 9, automatic
-- wraparound from 9 back to 0, and load priority
-- when Load and Enable are both active.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, test coverage and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY sequenceCounter_tb IS 
END sequenceCounter_tb; 

ARCHITECTURE Sim OF sequenceCounter_tb IS

component sequenceCounter IS 
PORT
	(
		unsignLoad : IN unsigned(3 downto 0);
		Load : IN std_logic;
		Enable : IN std_logic;
		Clkin : IN std_logic;
		unsignOut : OUT unsigned(3 downto 0)
	);
END component; 

SIGNAL unsignLoad : unsigned(3 downto 0) := (others => '0');
SIGNAL Load : std_logic := '0';
SIGNAL Enable : std_logic := '0';
SIGNAL Clkin : std_logic := '0';
SIGNAL unsignOut : unsigned(3 downto 0);

CONSTANT ClkPeriod : Time := 20 ns; --More than enough time
BEGIN 

DUT : sequenceCounter port map ( unsignLoad => unsignLoad, Load => Load, Enable => Enable, Clkin => Clkin, unsignOut => unsignOut ); 

CLK : PROCESS
	BEGIN 
		Clkin <= '0'; wait for ClkPeriod/2; 
		Clkin <= '1'; wait for ClkPeriod/2;
END Process;

STIM : PROCESS							  --   Here furthest from next clock rise
	BEGIN									  --   __↓   __    __    __
	wait until falling_edge(Clkin); -- _|  |__|  |__|  |__|  |_

   --Start	
	assert unsignOut = 0 report "Start wrong (/= 0)" severity error; --Should start on 0
	
	--Enable
	wait for ClkPeriod*3;
	assert unsignOut = 0 report "Enable wrong (/= 0)" severity error; --Should stay on 0 (enable = 0)
	
	Enable <= '1';
	wait for ClkPeriod*3;
	assert unsignOut = 3 report "Enable wrong (= 0)" severity error; --Should not still be 0 (enable = 1)
	
	--Load
	unsignLoad <= "0000";
	Enable <= '0';
	wait for ClkPeriod;
	assert unsignOut /= 0 report "Load wrong (load changed with load = 0)" severity error; --Should not be set to 0 yet
	
	load <= '1';
	wait for ClkPeriod;
	assert unsignOut = 0 report "Load wrong (Not changed when load = 1)" severity error; --Should be set to 0
	
	unsignLoad <= "0001";
	wait for ClkPeriod*3; --extra time to make sure. 												<o>
							--								        												 |
							--                             												/ \
	assert unsignOut =1  report "Load wrong (not changed when load bits changed and load stayed 1 throughout)" severity error; --Should change load = 1
	
	load <= '0';
	unsignLoad <= "0000";
	wait for ClkPeriod;
	assert unsignOut =1  report "Load wrong (Changed when load = 0 and load bits change on the falling edge of the clock at once  )" severity error; --Should not change load = 0
	
	--Test all number (0-9 and wrap)
	Enable <= '1';
	load <= '1';
	wait for ClkPeriod;
	load <= '0';
	assert unsignOut =0  report "0 wrong (0-9 test failed at 0)" severity error; --Starting at 0
	
	wait for ClkPeriod;
	assert unsignOut =1  report "1 wrong (0-9 test failed at 1)" severity error; --Should be 1
	
	wait for ClkPeriod;
	assert unsignOut =2  report "2 wrong (0-9 test failed at 2)" severity error; --Should be 2
	
	wait for ClkPeriod;
	assert unsignOut =3  report "3 wrong (0-9 test failed at 3)" severity error; --Should be 3
	
	wait for ClkPeriod;
	assert unsignOut =4  report "4 wrong (0-9 test failed at 4)" severity error; --Should be 4
	
	wait for ClkPeriod;
	assert unsignOut =5  report "5 wrong (0-9 test failed at 5)" severity error; --Should be 5
	
	wait for ClkPeriod;
	assert unsignOut =6  report "6 wrong (0-9 test failed at 6)" severity error; --Should be 6
	
	wait for ClkPeriod;
	assert unsignOut =7  report "7 wrong (0-9 test failed at 7)" severity error; --Should be 7
	
	wait for ClkPeriod;
	assert unsignOut =8  report "8 wrong (0-9 test failed at 8)" severity error; --Should be 8
	
	wait for ClkPeriod;
	assert unsignOut =9  report "9 wrong (0-9 test failed at 9)" severity error; --Should be 9
	
	wait for ClkPeriod;
	assert unsignOut =0  report "0 wrong (0-9 test failed at 0 wraped)" severity error; --Should be 0
	
	--Load vs enable (next clock should have load and not count
	unsignLoad <= "0111";
	Load <= '1';
	
	wait for ClkPeriod;
	assert unsignOut =7 report "Load vs enble wrong (load first when both 1)" severity error; --Should be = unsignedload
	
	report "sequenceCounter_tb done: no errors above means all tests passed";
   wait for 100 ns;
   assert false report "simulation ended" severity failure;
END PROCESS;

END Sim;
