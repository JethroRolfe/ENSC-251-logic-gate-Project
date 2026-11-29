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

SIGNAL 

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : genericLoadClearReg port map ( Load => Load, Clear => Clear, Enable => Enable, Clkin => Clkin, RegOut => RegOut ); 

CLK : PROCESS

END Sim;
