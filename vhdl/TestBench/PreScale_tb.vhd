LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY PreScale_tb IS 
END PreScale_tb; 

ARCHITECTURE Sim OF PreScale_tb IS

component PreScale IS 
GENERIC (N : INTEGER := 1 ); --N can be any interger
PORT
	(
		Clkin : IN std_logic;
		Clkout : OUT std_logic
	);
END component; 

SIGNAL Clkin : std_logic := '0';
SIGNAL Clkout : std_logic;

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : PreScale port map ( Clkin => Clkin, Clkout => Clkout ); 

CLK : PROCESS

END Sim;
