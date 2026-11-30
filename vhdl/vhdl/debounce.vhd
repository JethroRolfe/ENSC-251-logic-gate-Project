-- File: debounce.vhd
-- Group: 35
-- Authors: Yatin Mittal
--
-- Purpose:
-- Synchronizes and debounces active-low pushbuttons.
-- Produces a stable output signal only after the
-- button input has remained unchanged for 2^N clocks.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, verification
-- and testing.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY debounce IS 
GENERIC ( 
  N : INTEGER := 20
  );

PORT (
    Clkin    : IN std_logic;
    ButtonIn : IN std_logic;
    Clean    : OUT std_logic
);
END debounce; 

ARCHITECTURE Behavior OF debounce IS 

SIGNAL Sync0 : std_logic := '0';
SIGNAL Sync1 : std_logic := '0';

SIGNAL Counter : unsigned(N-1 downto 0) := (others => '0');

SIGNAL State : std_logic := '0'; 

BEGIN  

PROCESS (Clkin) 
BEGIN 

IF rising_edge(Clkin) THEN 

-- active low button to active high signal 
Sync0 <= NOT ButtonIn; 
Sync1 <= Sync0;

  IF Sync1 = State THEN 

    Counter <= (others => '0');

  ELSE 

    Counter <= Counter + 1; 

  IF Counter = (2**N)-1 THEN
            State <= Sync1;
            Counter <= (others => '0');
        END IF;

    END IF;

END IF;

END PROCESS;

Clean <= State;

END Behavior;
