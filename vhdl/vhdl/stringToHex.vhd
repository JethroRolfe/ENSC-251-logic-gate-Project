-- File: stringToHex.vhd
-- Group: 35
-- Authors: Jethro Rolfe 
--
-- Purpose:
-- Converts a single character into the corresponding
-- seven-segment display pattern. Supports the letters,
-- digits and symbols required by the reaction timer game.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, verification
-- and testing.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY stringToHex is 
	Port ( char : in  string( 1 to 1 );
			 Y : out std_logic_vector( 6 downto 0 ) );
END stringToHex;

ARCHITECTURE Behaviour OF stringToHex IS
BEGIN
PROCESS (char)
BEGIN
    case char(1) is
					when 'A' | 'a' => Y <= "0001000";  -- A
					when 'B' | 'b' => Y <= "0000011";  -- b 
					when 'C' | 'c' => Y <= "1000110";  -- C
					when 'D' | 'd' => Y <= "0100001";  -- d  
					when 'E' | 'e' => Y <= "0000110";  -- E
					when 'F' | 'f' => Y <= "0001110";  -- F
					when 'G' | 'g' => Y <= "1000010";  -- G
					when 'H' | 'h' => Y <= "0001001";  -- H
					when 'I' | 'i' => Y <= "1001111";  -- I  
					when 'J' | 'j' => Y <= "1100001";  -- J
					when 'L' | 'l' => Y <= "1000111";  -- L
					when 'N' | 'n' => Y <= "1001000";  -- N 
					when 'O' | 'o' => Y <= "1000000";  -- O
					when 'P' | 'p' => Y <= "0001100";  -- P
					when 'Q' | 'q' => Y <= "0011000";  -- q
					when 'R' | 'r' => Y <= "0101111";  -- r
					when 'S' | 's' => Y <= "0010010";  -- S  
					when 'T' | 't' => Y <= "0000111";  -- t
					when 'U' | 'u' => Y <= "1000001";  -- U
					when 'Y' | 'y' => Y <= "0010001";  -- y

					when '0' => Y <= "1000000";  -- 0
					when '1' => Y <= "1111001";  -- 1
					when '2' => Y <= "0100100";  -- 2
					when '3' => Y <= "0110000";  -- 3
					when '4' => Y <= "0011001";  -- 4
					when '5' => Y <= "0010010";  -- 5
					when '6' => Y <= "0000010";  -- 6
					when '7' => Y <= "1111000";  -- 7
					when '8' => Y <= "0000000";  -- 8
					when '9' => Y <= "0011000";  -- 9

      -- rough approximations: avoid these in words
      when 'K' | 'k' => Y <= "0001010";  -- K~
      when 'M' | 'm' => Y <= "1101010";  -- M~
      when 'V' | 'v' => Y <= "1100011";  -- v~ (small u)
      when 'W' | 'w' => Y <= "1010101";  -- W~
      when 'X' | 'x' => Y <= "0001001";  -- X~ (same as H)
      when 'Z' | 'z' => Y <= "0100100";  -- Z~ (same as 2)

      -- symbols
      when '-'       => Y <= "0111111";  -- middle bar
      when '_'       => Y <= "1110111";  -- bottom bar
      when ' '       => Y <= "1111111";
      when others    => Y <= "1111111"; -- no segment on
    end case;
END PROCESS;
END Behaviour;
