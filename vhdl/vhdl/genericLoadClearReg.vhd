-- File: genericLoadClearReg.vhd
-- Group: 35
-- Authors: Jethro Rolfe
-- Purpose: N-bit register with load enable and synchronous clear
-- Student Jethro Rolfe - 301638971; Student Kael Wickenhauser - 301643045; Student Yatin Mittal - 301642120

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY genericLoadClearReg  IS 
GENERIC (N : INTEGER := 1 ); --N can be any interger
PORT
	(
		Load : IN std_logic_vector(N-1 downto 0);
		Clear : IN std_logic;
		Enable : IN std_logic;
		Clkin : IN std_logic;
		RegOut : OUT std_logic_vector(N-1 downto 0)
	);
END genericLoadClearReg;

ARCHITECTURE Behavior OF genericLoadClearReg IS

SIGNAL RegData : std_logic_vector(N-1 downto 0) := (OTHERS => '0');

BEGIN
PROCESS (Clkin)
BEGIN

IF rising_edge(Clkin) THEN
IF Clear = '1' THEN
RegData <= (OTHERS => '0');
ELSIF Enable = '1' THEN
RegData <= Load;
END IF;
END IF;

END PROCESS;

RegOut <= RegData;

END Behavior;
