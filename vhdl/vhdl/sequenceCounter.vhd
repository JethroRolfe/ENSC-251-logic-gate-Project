-- File: sequenceCounter.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Loadable decimal sequence counter that counts
-- from 0 to 9 and wraps back to 0. Used as the
-- moving sequence that players attempt to stop
-- on the target digit.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, verification
-- and testing.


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
count <= unsignLoad; -- load
ELSIF Enable = '1' THEN
IF count = 9 THEN -- next clock cycle go to 0
count <= (OTHERS => '0'); 
ELSE
count <= count+1; -- Count +1
END IF;
END IF;
END IF;

END PROCESS;

unsignOut <= count;

END Behavior;
