LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY sequenceCounter_tb IS 
END sequenceCounter_tb; 

ARCHITECTURE Sim OF sequenceCounter_tb IS

component sequenceCounter IS 
PORT
	(
		unsignLoad : IN unsigned(3 downto 0);
		Load : IN std_logic;
		Enable : IN std_logic;
		Clkin : IN std_logic;
		unsignOut : OUT unsigned(3 downto 0)
	);
END component; 

SIGNAL unsignLoad : unsigned(3 downto 0) := (others => '0');
SIGNAL Load : std_logic := '0';
SIGNAL Enable : std_logic := '0';
SIGNAL Clkin : std_logic := '0';
SIGNAL unsignOut : unsigned(3 downto 0);

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : sequenceCounter port map ( unsignLoad => unsignLoad, Load => Load, Enable => Enable, Clkin => Clkin, unsignOut => unsignOut ); 

CLK : PROCESS

END Sim;
