-- File: resultReg_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Functional verification of resultReg.
-- Verifies loading, enable control,
-- value holding, clear operation,
-- clear priority and all valid 4-bit values.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY resultReg_tb IS
END resultReg_tb;

ARCHITECTURE Sim OF resultReg_tb IS

component resultReg IS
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

CONSTANT N : INTEGER := 4; --4 bits, same size as the game uses
SIGNAL Load : std_logic_vector(N-1 downto 0) := (others => '0');
SIGNAL Clear : std_logic := '0';
SIGNAL Enable : std_logic := '0';
SIGNAL Clkin : std_logic := '0';
SIGNAL RegOut : std_logic_vector(N-1 downto 0);

CONSTANT ClkPeriod : Time := 20 ns; --More than enough time
BEGIN

DUT : resultReg generic map ( N => N ) port map ( Load => Load, Clear => Clear, Enable => Enable, Clkin => Clkin, RegOut => RegOut );

CLK : PROCESS
	BEGIN
		Clkin <= '0'; wait for ClkPeriod/2;
		Clkin <= '1'; wait for ClkPeriod/2;
END Process;

STIM : PROCESS							  --   Here furthest from next clock rise
	BEGIN									  --   __↓   __    __    __
	wait until falling_edge(Clkin); -- _|  |__|  |__|  |__|  |_

   --Start
	assert RegOut = "0000" report "Start wrong (/= 0000)" severity error; --Should start on 0000

	--Enable
	Load <= "1010";
	wait for ClkPeriod*3;
	assert RegOut = "0000" report "Enable wrong (loaded with enable = 0)" severity error; --Should stay on 0000 (enable = 0)

	Enable <= '1';
	wait for ClkPeriod;
	assert RegOut = "1010" report "Enable wrong (not loaded with enable = 1)" severity error; --Should be 1010 (enable = 1)

	--Load
	Load <= "0101";
	wait for ClkPeriod*3;
	assert RegOut = "0101" report "Load wrong (not changed when load bits changed and enable stayed 1 throughout)" severity error; --Should change to 0101

	Enable <= '0';
	Load <= "0000";
	wait for ClkPeriod;
	assert RegOut = "0101" report "Load wrong (Changed when enable = 0 and load bits change on the falling edge of the clock at once)" severity error; --Should not change enable = 0

	wait for ClkPeriod*3;
	assert RegOut = "0101" report "Load wrong (did not hold with enable = 0)" severity error; --Should hold 0101

	--Clear
	Enable <= '0';
	Clear <= '1';
	wait for ClkPeriod;
	assert RegOut = "0000" report "Clear wrong (did not clear)" severity error; --Should be 0000
	
	--Clear vs Enable
	Clear <= '0';
	Enable <= '1';
	Load <= "1111";
	wait for ClkPeriod;
	Clear <= '1';                --Enable still 1
	wait for ClkPeriod;
	assert RegOut = "0000" report "Clear vs Enable wrong (Clear should win)" severity error; --Should be 0000
	
	--After Clear
	Clear <= '0';
	wait for ClkPeriod;
	assert RegOut = "1111" report "After clear wrong (did not load again)" severity error; --Should load 1111 again

	--Test all numbers (0000-1111)
	Enable <= '1';
	Load <= "0000";
	wait for ClkPeriod;
	assert RegOut = "0000" report "0000 wrong (all numbers test failed at 0)" severity error; --Should be 0000

	Load <= "0001";
	wait for ClkPeriod;
	assert RegOut = "0001" report "0001 wrong (all numbers test failed at 1)" severity error; --Should be 0001

	Load <= "0010";
	wait for ClkPeriod;
	assert RegOut = "0010" report "0010 wrong (all numbers test failed at 2)" severity error; --Should be 0010

	Load <= "0011";
	wait for ClkPeriod;
	assert RegOut = "0011" report "0011 wrong (all numbers test failed at 3)" severity error; --Should be 0011

	Load <= "0100";
	wait for ClkPeriod;
	assert RegOut = "0100" report "0100 wrong (all numbers test failed at 4)" severity error; --Should be 0100

	Load <= "0101";
	wait for ClkPeriod;
	assert RegOut = "0101" report "0101 wrong (all numbers test failed at 5)" severity error; --Should be 0101

	Load <= "0110";
	wait for ClkPeriod;
	assert RegOut = "0110" report "0110 wrong (all numbers test failed at 6)" severity error; --Should be 0110

	Load <= "0111";
	wait for ClkPeriod;
	assert RegOut = "0111" report "0111 wrong (all numbers test failed at 7)" severity error; --Should be 0111

	Load <= "1000";
	wait for ClkPeriod;
	assert RegOut = "1000" report "1000 wrong (all numbers test failed at 8)" severity error; --Should be 1000

	Load <= "1001";
	wait for ClkPeriod;
	assert RegOut = "1001" report "1001 wrong (all numbers test failed at 9)" severity error; --Should be 1001

	Load <= "1010";
	wait for ClkPeriod;
	assert RegOut = "1010" report "1010 wrong (all numbers test failed at 10)" severity error; --Should be 1010

	Load <= "1011";
	wait for ClkPeriod;
	assert RegOut = "1011" report "1011 wrong (all numbers test failed at 11)" severity error; --Should be 1011

	Load <= "1100";
	wait for ClkPeriod;
	assert RegOut = "1100" report "1100 wrong (all numbers test failed at 12)" severity error; --Should be 1100

	Load <= "1101";
	wait for ClkPeriod;
	assert RegOut = "1101" report "1101 wrong (all numbers test failed at 13)" severity error; --Should be 1101

	Load <= "1110";
	wait for ClkPeriod;
	assert RegOut = "1110" report "1110 wrong (all numbers test failed at 14)" severity error; --Should be 1110

	Load <= "1111";
	wait for ClkPeriod;
	assert RegOut = "1111" report "1111 wrong (all numbers test failed at 15)" severity error; --Should be 1111

	report "resultReg_tb done: no errors above means all tests passed";
   wait for 100 ns;
   assert false report "simulation ended" severity failure;
END PROCESS;

END Sim;
