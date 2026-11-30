-- File: debounce_tb.vhd
-- Group: 35
-- Authors: Yatin Mittal
--
-- Purpose:
-- Functional verification of the debounce module.
-- Verifies bounce rejection, stable button press
-- detection, and stable button release detection.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY debounce_tb IS 
  END debounce_tb;

ARCHITECTURE Sim OF debounce_tb IS 

component debounce IS 
GENERIC ( 
  N : INTEGER := 20 
  ); 

PORT ( 
    Clkin    : IN std_logic;
    ButtonIn : IN std_logic;
    Clean    : OUT std_logic
);
END component;

SIGNAL Clkin : std_logic := '0';
SIGNAL ButtonIN : std_logic := '1'; 
SIGNAL Clean : std_logic;

CONSTANT ClkPeriod : TIME := 20ns; 

BEGIN 

DUT : debounce 
  generic map (N => 3) 
  port map ( 
    Clkin  => Clkin, 
    ButtonIn => ButtonIn,
    Clean => Clean
    );

  CLK : PROCESS 
  BEGIN 
    Clkin <= '0'; 
    wait for ClkPeriod/2;

    Clkin <= '1';
    wait for ClkPeriod/2;
END PROCESS;

STIM : PROCESS 
  BEGIN 

  -- Initial State

    wait for ClkPeriod*5;

    assert Clean = '0' 
    report "Initial state wrong" 
    severity error;

  -- simulated bounce press

  ButtonIn <= '0'; 
wait for ClkPeriod;
  ButtonIn <= '1'; 
wait for ClkPeriod;
  ButtonIn <= '0'; 
wait for ClkPeriod;
  ButtonIn <= '1'; 
wait for ClkPeriod;

  assert Clean = '0' 
  report "Bounce incorrectly accepted" 
  severity error; 

-- stable press 

ButtonIn <= '0';

wait for ClkPeriod*20; 

assert Clean = '1' 
  report "Stable Press not detected" 
  severity error;

--simulated bounce release 

ButtonIn <= '1';
wait for ClkPeriod;

ButtonIn <= '0';
wait for ClkPeriod;

ButtonIn <= '1';
wait for ClkPeriod;

ButtonIn <= '0';
wait for ClkPeriod;

  assert Clean = '1'
  report "bounce release incorrectly accepted" 
  severity error;

-- Stable release

ButtonIn <= '1';

wait for ClkPeriod*20; 

  assert Clean = '0' 
  report "Stable release not detected"
  severity error;

report "debounce tb done, all tests passed";
wait for 100 ns; 

  assert false
  report "simulation ended" 
  severity failure; 

END PROCESS;

END SIM; 
