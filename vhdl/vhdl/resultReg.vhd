-- Student Jethro Rolfe - 301638971; Student Kael Wickenhauser - 301643045; Student Yatin Mittal - 301642120

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY resultReg  IS 
GENERIC (N : INTEGER := 1 ); --N can be any interger
PORT
	(
		Load : IN std_logic_vector(N-1 downto 0);
		Clear : IN std_logic;
		Enable : IN std_logic;
		Clkin : IN std_logic;
		RegOut : OUT std_logic_vector(N-1 downto 0)
	);
END resultReg;

ARCHITECTURE Behavior OF resultReg IS
component genericLoadClearReg  IS 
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
BEGIN

LCR0 : genericLoadClearReg generic map ( N => N ) port map (Load => Load, Clear => Clear, Enable => Enable, Clkin => Clkin, RegOut => RegOut );

END Behavior;
