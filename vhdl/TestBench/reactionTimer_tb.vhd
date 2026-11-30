-- File: reactionTimer_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe, Yatin Mittal
--
-- Purpose:
-- Functional verification of the top-level
-- reactionTimerGame module. Verifies board-level
-- connections including HEX displays, LEDs,
-- pushbuttons, speed selection, and unused switch
-- behavior.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, test coverage and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY reactionTimer_tb IS 
END reactionTimer_tb; 

ARCHITECTURE Sim OF reactionTimer_tb IS

component reactionTimerGame IS 
GENERIC (EzN : INTEGER := 25;
			MedN : INTEGER := 24;
			HardN : INTEGER := 23;
			DebounceN : INTEGER := 20 );
PORT
	(
		CLOCK_50 : IN std_logic;
		KEY : IN std_logic_vector(3 downto 0);
		SW : IN std_logic_vector(9 downto 0);
		LEDR : OUT std_logic_vector(9 downto 0);
		HEX0 : OUT std_logic_vector(6 downto 0);
		HEX1 : OUT std_logic_vector(6 downto 0);
		HEX2 : OUT std_logic_vector(6 downto 0);
		HEX3 : OUT std_logic_vector(6 downto 0);
		HEX4 : OUT std_logic_vector(6 downto 0);
		HEX5 : OUT std_logic_vector(6 downto 0)
	);
END component; 

SIGNAL CLOCK_50 : std_logic := '0';
SIGNAL KEY : std_logic_vector(3 downto 0) := (others => '1');
SIGNAL SW : std_logic_vector(9 downto 0) := (others => '0');
SIGNAL LEDR : std_logic_vector(9 downto 0);
SIGNAL HEX0 : std_logic_vector(6 downto 0);
SIGNAL HEX1 : std_logic_vector(6 downto 0);
SIGNAL HEX2 : std_logic_vector(6 downto 0);
SIGNAL HEX3 : std_logic_vector(6 downto 0);
SIGNAL HEX4 : std_logic_vector(6 downto 0);
SIGNAL HEX5 : std_logic_vector(6 downto 0);

CONSTANT ClkPeriod : TIME := 20 ns ; --worst case 
BEGIN 

DUT : reactionTimerGame generic map ( EzN => 10, MedN => 9, HardN => 8, DebounceN => 1 ) port map ( CLOCK_50 => CLOCK_50, KEY => KEY, SW => SW, LEDR => LEDR, HEX0 => HEX0, HEX1 => HEX1, HEX2 => HEX2, HEX3 => HEX3, HEX4 => HEX4, HEX5 => HEX5 ); 

CLK : PROCESS
	BEGIN
		CLOCK_50 <= '0'; wait for ClkPeriod/2;
		CLOCK_50 <= '1'; wait for ClkPeriod/2;
END Process;


STIM : PROCESS							     --   Here furthest from next clock rise
	BEGIN									     --   __↓   __    __    __
	wait until falling_edge(CLOCK_50); -- _|  |__|  |__|  |__|  |_

	--Start
	SW <= "0000000001";
	wait for ClkPeriod*3;
	assert HEX5 = "0010010" report "Start wrong (HEX5 /= S)" severity error; --Should be S
	assert HEX0 = "1111111" report "Start wrong (HEX0 /= blank)" severity error; --Should be blank
	assert LEDR = "0100000001" report "Start wrong (LEDR)" severity error; --Should be speed 001

	--Press start
	KEY <= "1101";
	wait for ClkPeriod*8;
	KEY <= "1111";
	wait for ClkPeriod*8;
	assert HEX5 = "0000110" report "Press start wrong (HEX5 /= E)" severity error; --Should be E
	assert HEX4 = "0100100" report "Press start wrong (HEX4 /= Z)" severity error; --Should be Z

	--Unused switches
	SW <= "1111111001";
	wait for ClkPeriod*3;
	assert HEX5 = "0000110" report "SW 9-3 wrong (changed the game)" severity error; --Should still be E

	report "reactionTimer_tb done: no errors above means all tests passed";
	wait for 100 ns;
	assert false report "simulation ended" severity failure;
END PROCESS;
END Sim;
