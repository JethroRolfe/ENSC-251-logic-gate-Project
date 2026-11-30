-- File: scoreCompare.vhd
-- Group: 35
-- Authors: Jethro Rolfe, Yatin Mittal
--
-- Purpose:
-- Calculates a player's score using the absolute
-- difference between the target digit and the
-- digit at which the player stopped.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, verification
-- and testing.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY scoreCompare is 
	Port ( ChoosenNumber, PausedAtNumber : in  unsigned( 3 downto 0 );
			 Score : out unsigned( 3 downto 0 ) );
END scoreCompare;

ARCHITECTURE Behaviour OF scoreCompare IS
BEGIN
        Score <= to_unsigned(abs(to_integer(ChoosenNumber)-to_integer(PausedAtNumber)), 4); --abs difference of tbe 2 numbers
END Behaviour;
