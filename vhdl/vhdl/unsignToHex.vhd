-- File: unsignToHex.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Converts decimal digits 0 through 9 into
-- seven-segment display patterns. Values
-- 10 through 15 produce a blank display.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, verification
-- and testing.


LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY unsignToHex is 
	Port ( D : in  unsigned( 3 downto 0 );
			 Y : out std_logic_vector( 6 downto 0 ) );
END unsignToHex;

ARCHITECTURE Behaviour OF unsignToHex IS
BEGIN
    with D select
        Y <= "1000000" when "0000",   -- 0
             "1111001" when "0001",   -- 1
				 "0100100" when "0010",   -- 2
				 "0110000" when "0011",   -- 3
				 "0011001" when "0100",   -- 4
				 "0010010" when "0101",   -- 5
				 "0000010" when "0110",   -- 6
				 "1111000" when "0111",   -- 7
				 "0000000" when "1000",   -- 8
				 "0011000" when "1001",   -- 9
				 "1111111" when others; -- no segment on
END Behaviour;
