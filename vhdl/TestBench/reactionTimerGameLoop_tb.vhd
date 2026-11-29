LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY reactionTimerGameLoop_tb IS 
END reactionTimerGameLoop_tb; 

ARCHITECTURE Sim OF reactionTimerGameLoop_tb IS

component reactionTimerGameLoop IS 
GENERIC (EzN : INTEGER := 25 ); --Compare screen speed, 2^25 / 50 MHz (same as Ez)
PORT
	(
		Clkin : IN std_logic;
		KEY : IN std_logic_vector(3 downto 0); --KEY0 Stop, KEY1 Start/Next, KEY3 Hard Reset (active low)
		SW : IN std_logic_vector(2 downto 0); --001 Ez, 010 Med, 100 Hard
		HexOut : OUT std_logic_vector(41 downto 0); --HEX5 is 41 downto 35 ... HEX0 is 6 downto 0
		LEDR : OUT std_logic_vector(9 downto 0)
	);
END component; 

SIGNAL Clkin : std_logic := '0';
SIGNAL KEY : std_logic_vector(3 downto 0) := (others => '0');
SIGNAL SW : std_logic_vector(2 downto 0) := (others => '0');
SIGNAL HexOut : std_logic_vector(41 downto 0);
SIGNAL LEDR : std_logic_vector(9 downto 0);

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : reactionTimerGameLoop port map ( Clkin => Clkin, KEY => KEY, SW => SW, HexOut => HexOut, LEDR => LEDR ); 

CLK : PROCESS

END Sim;
