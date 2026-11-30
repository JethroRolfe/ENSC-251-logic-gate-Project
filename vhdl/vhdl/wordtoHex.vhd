-- File: wordToHex.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Converts a six-character word into six
-- seven-segment display patterns (HEX5 to HEX0)
-- using six instances of stringToHex.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, verification
-- and testing.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY wordtoHex is 
	Port ( mustBe6Char : in  string( 1 to 6 );  					--Must be 6 chars
			  WordOut : out std_logic_vector( 41 downto 0 ) ); --6 char ready for hex
END wordtoHex;

ARCHITECTURE Behaviour OF wordtoHex IS
component stringToHex is
	Port ( char : in  string( 1 to 1 );
			 Y : out std_logic_vector( 6 downto 0 ) );
END component;
BEGIN

U1 : stringToHex port map ( char => mustBe6Char(6 to 6), Y => WordOut(6 downto 0) );  --The 6 chars
U2 : stringToHex port map ( char => mustBe6Char(5 to 5), Y => WordOut(13 downto 7) );
U3 : stringToHex port map ( char => mustBe6Char(4 to 4), Y => WordOut(20 downto 14) );
U4 : stringToHex port map ( char => mustBe6Char(3 to 3), Y => WordOut(27 downto 21) );
U5 : stringToHex port map ( char => mustBe6Char(2 to 2), Y => WordOut(34 downto 28) );
U6 : stringToHex port map ( char => mustBe6Char(1 to 1), Y => WordOut(41 downto 35) );
END Behaviour;
