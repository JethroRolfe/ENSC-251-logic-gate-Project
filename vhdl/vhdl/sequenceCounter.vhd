-- Student Jethro Rolfe - 301638971; Student Kael Wickenhauser - 301643045; Student Yatin Mittal - 301642120

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY sequenceCounter  IS 
PORT
	(
		unsignLoad : IN unsigned(3 downto 0);
		Load : IN std_logic;
		Enable : IN std_logic;
		Clkin : IN std_logic;
		unsignOut : OUT unsigned(3 downto 0)
	);
END sequenceCounter;

ARCHITECTURE Behavior OF sequenceCounter IS
SIGNAL count : unsigned(3 DOWNTO 0) := (OTHERS => '0');
BEGIN
PROCESS (Clkin)
BEGIN

IF rising_edge(Clkin) THEN
IF Load = '1' THEN
count <= unsignLoad;
ELSIF Enable = '1' THEN
IF count = 9 THEN
count <= (OTHERS => '0');
ELSE
count <= count+1;
END IF;
END IF;
END IF;

END PROCESS;

unsignOut <= count;

END Behavior;
