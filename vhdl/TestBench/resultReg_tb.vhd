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

SIGNAL 

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : resultReg port map ( Load => Load, Clear => Clear, Enable => Enable, Clkin => Clkin, RegOut => RegOut ); 

CLK : PROCESS

END Sim;
