-- File: scoreCompare.vhd
-- Group: 35
-- Authors: Jethro Rolfe
-- Purpose: Score as abs(paused digit - target digit)
LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY scoreCompare is 
	Port ( ChoosenNumber, PausedAtNumber : in  unsigned( 3 downto 0 );
			 Score : out unsigned( 3 downto 0 ) );
END scoreCompare;

ARCHITECTURE Behaviour OF scoreCompare IS
BEGIN
        Score <= to_unsigned(abs(to_integer(ChoosenNumber)-to_integer(PausedAtNumber)), 4);
END Behaviour;