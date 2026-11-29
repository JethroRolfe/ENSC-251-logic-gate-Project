LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY reactionTimer_tb IS 
END reactionTimer_tb; 

ARCHITECTURE Sim OF reactionTimer_tb IS

component reactionTimerGame IS 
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
SIGNAL KEY : std_logic_vector(3 downto 0) := (others => '0');
SIGNAL SW : std_logic_vector(9 downto 0) := (others => '0');
SIGNAL LEDR : std_logic_vector(9 downto 0);
SIGNAL HEX0 : std_logic_vector(6 downto 0);
SIGNAL HEX1 : std_logic_vector(6 downto 0);
SIGNAL HEX2 : std_logic_vector(6 downto 0);
SIGNAL HEX3 : std_logic_vector(6 downto 0);
SIGNAL HEX4 : std_logic_vector(6 downto 0);
SIGNAL HEX5 : std_logic_vector(6 downto 0);

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : reactionTimerGame port map ( CLOCK_50 => CLOCK_50, KEY => KEY, SW => SW, LEDR => LEDR, HEX0 => HEX0, HEX1 => HEX1, HEX2 => HEX2, HEX3 => HEX3, HEX4 => HEX4, HEX5 => HEX5 ); 

CLK : PROCESS

END Sim;
