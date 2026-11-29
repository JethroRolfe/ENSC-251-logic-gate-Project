-- Student Jethro Rolfe - 301638971; Student Kael Wickenhauser - 301643045; Student Yatin Mittal - 301642120

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY PreScale  IS 
GENERIC (N : INTEGER := 1 ); --N can be any interger
PORT
	(
		Clkin : IN std_logic;
		Clkout : OUT std_logic
	);
END PreScale;

ARCHITECTURE Behavior OF PreScale IS
SIGNAL count : unsigned(N-1 DOWNTO 0) := (OTHERS => '0');
BEGIN
PROCESS (Clkin)
BEGIN

IF rising_edge(Clkin) THEN
count <= count+1;
END IF;

END PROCESS;

Clkout <= '1' WHEN count = (2**N)-1 ELSE '0';

END Behavior;
