-- File: reactionTimer.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Top-level module connecting the reaction timer game
-- to the DE10-Standard FPGA board. Maps switches,
-- pushbuttons, LEDs and HEX displays to the game logic.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, verification
-- and testing.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY reactionTimerGame  IS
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
END reactionTimerGame;

ARCHITECTURE Behavior OF reactionTimerGame IS

SIGNAL HexOut : std_logic_vector(41 downto 0);

component reactionTimerGameLoop is
GENERIC (EzN : INTEGER := 25;
			MedN : INTEGER := 24;
			HardN : INTEGER := 23;
			DebounceN : INTEGER := 20 );
PORT
	(
		Clkin : IN std_logic;
		KEY : IN std_logic_vector(3 downto 0);
		SW : IN std_logic_vector(2 downto 0);
		HexOut : OUT std_logic_vector(41 downto 0);
		LEDR : OUT std_logic_vector(9 downto 0)
	);
END component;

BEGIN

GL0 : reactionTimerGameLoop generic map ( EzN => EzN, MedN => MedN, HardN => HardN, DebounceN => DebounceN ) port map ( Clkin => CLOCK_50, KEY => KEY, SW => SW(2 downto 0), HexOut => HexOut, LEDR => LEDR );

HEX5 <= HexOut(41 downto 35);
HEX4 <= HexOut(34 downto 28);
HEX3 <= HexOut(27 downto 21);
HEX2 <= HexOut(20 downto 14);
HEX1 <= HexOut(13 downto 7);
HEX0 <= HexOut(6 downto 0);

END Behavior;
