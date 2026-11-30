-- File: PreScale.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Generic clock prescaler. Generates a one-clock-cycle pulse
-- every 2^N input clock cycles.
--
-- Responsibility:
-- The named author is responsible for this code and can explain
-- its design, implementation, verification and testing.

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

Clkout <= '1' WHEN count = (2**N)-1 ELSE '0'; -- When max size of count, clkout = 1

END Behavior;
