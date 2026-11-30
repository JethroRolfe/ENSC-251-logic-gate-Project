-- File: genericLoadClearReg_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Functional verification of genericLoadClearReg.
-- Verifies initialization, loading, enable control,
-- value holding, clear operation, and clear priority.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY genericLoadClearReg_tb IS
END genericLoadClearReg_tb;

ARCHITECTURE Sim OF genericLoadClearReg_tb IS

component genericLoadClearReg IS
GENERIC (N : INTEGER := 1 ); --N can be any interger
PORT
	(
		Load : IN std_logic_vector(N-1 downto 0);
		Clear : IN std_logic;
		Enable : IN std_logic;
		Clkin : IN std_logic;
		RegOut : OUT std_logic_vector(N-1 downto 0)
	);
END component;

CONSTANT N : INTEGER := 1; --1 bits small, resultReg N will be 4
SIGNAL Load : std_logic_vector(N-1 downto 0) := (others => '0');
SIGNAL Clear : std_logic := '0';
SIGNAL Enable : std_logic := '0';
SIGNAL Clkin : std_logic := '0';
SIGNAL RegOut : std_logic_vector(N-1 downto 0);

CONSTANT ClkPeriod : Time := 20 ns; --More than enough time
BEGIN

DUT : genericLoadClearReg generic map ( N => N ) port map ( Load => Load, Clear => Clear, Enable => Enable, Clkin => Clkin, RegOut => RegOut );

CLK : PROCESS
	BEGIN
		Clkin <= '0'; wait for ClkPeriod/2;
		Clkin <= '1'; wait for ClkPeriod/2;
END Process;

STIM : PROCESS							  --   Here furthest from next clock rise
	BEGIN									  --   __↓   __    __    __
	wait until falling_edge(Clkin); -- _|  |__|  |__|  |__|  |_

   --Start
	assert RegOut = "0" report "Start wrong (/= 0000)" severity error; --Should start on 0000

	--Enable
	Load <= "1";
	wait for ClkPeriod*3;
	assert RegOut = "0" report "Enable wrong (loaded with enable = 0)" severity error; --Should stay on 0000 (enable = 0)

	Enable <= '1';
	wait for ClkPeriod;
	assert RegOut = "1" report "Enable wrong (not loaded with enable = 1)" severity error; --Should be 1010 (enable = 1)

	--Load
	Load <= "0";
	wait for ClkPeriod*3;
	assert RegOut = "0" report "Load wrong (not changed when load bits changed and enable stayed 1 throughout)" severity error; --Should change to 0101

	Enable <= '0';
	Load <= "1";
	wait for ClkPeriod;
	assert RegOut = "0" report "Load wrong (Changed when enable = 0 and load bits change on the falling edge of the clock at once)" severity error; --Should not change enable = 0

	wait for ClkPeriod*3;
	assert RegOut = "0" report "Load wrong (did not hold with enable = 0)" severity error; --Should hold 0101

	--Clear
	Enable <= '0';
	Clear <= '1';
	wait for ClkPeriod;
	assert RegOut = "0" report "Clear wrong (did not clear)" severity error; --Should be 0000
	
	--Clear vs Enable
	Clear <= '0';
	Enable <= '1';
	Load <= "1";
	wait for ClkPeriod;
	Clear <= '1';                --Enable still 1
	wait for ClkPeriod;
	assert RegOut = "0" report "Clear vs Enable wrong (Clear should win)" severity error; --Should be 0000
	
	--After Clear
	Clear <= '0';
	wait for ClkPeriod;
	assert RegOut = "1" report "After clear wrong (did not load again)" severity error; --Should load 1111 again

	--Test all numbers (0000-1111)
	Enable <= '1';
	Load <= "0";
	wait for ClkPeriod;
	assert RegOut = "0" report "0 wrong (all numbers test failed at 0)" severity error; --Should be 0

	Load <= "1";
	wait for ClkPeriod;
	assert RegOut = "1" report "1 wrong (all numbers test failed at 1)" severity error; --Should be 1

	report "genericLoadClearReg_tb done: no errors above means all tests passed";
   wait for 100 ns;
   assert false report "simulation ended" severity failure;
END PROCESS;

END Sim;
