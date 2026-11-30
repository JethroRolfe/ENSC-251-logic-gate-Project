-- File: targetGenerator_tb.vhd
-- Group: 35
-- Authors: Yatin Mittal
-- Purpose: Self-checking testbench for targetGenerator. Checks the reset
--          value, that every target is 0 to 9, that all ten digits occur,
--          that the target holds between Latch pulses, that the sequence
--          repeats after a Clear (fixed seed), and that Clear beats Latch.
-- Responsibility: The named authors are responsible for this code
-- and can explain its design, implementation, and verification

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY targetGenerator_tb IS 
END targetGenerator_tb; 

ARCHITECTURE Sim OF targetGenerator_tb IS

component targetGenerator IS 
Port (
        Clkin : IN std_logic;
        Clear : IN std_logic;
        Latch : IN std_logic;
        Target : OUT unsigned(3 downto 0) 
    );
END component; 

SIGNAL Clkin : std_logic := '0'; 
SIGNAL Clear : std_logic := '1';
SIGNAL Latch : std_logic := '0'; 
SIGNAL Target : unsigned(3 downto 0);
SIGNAL Done : boolean := false; 

CONSTANT MaxWait : INTEGER := 20; --worst ccase is 15 rejected candidates in a row 

BEGIN 

DUT : targetGenerator port map ( Clkin => Clkin, Clear => Clear, Latch => Latch, Target => Target ); 

CLK : PROCESS
BEGIN 
    WHILE NOT Done LOOP 
      Clkin <= '0'; WAIT FOR 10 ns; 
      Clkin <= '1'; WAIT FOR 10 ns; 
    END LOOP; 
    WAIT;
END PROCESS;

STIM : PROCESS 
  TYPE SeenType IS ARRAY (0 to 9) OF boolean;
  VARIABLE Seen : SeenType := (OTHERS => false); 
  VARIABLE FirstTarget, T, Held : unsigned(3 downto 0); 

  PROCEDURE Tick (n : IN INTEGER) IS 
  BEGIN 
      FOR K IN 1 TO n LOOP
        WAIT UNTIL rising_edge(Clkin); 
    END LOOP;
  END PROCEDURE; 
BEGIN 
-- Test 1: reset value
Clear <= '1'; Tick(3); 
ASSERT Target = 0 REPORT "FAIL: target not 0 after reset" SEVERITY ERROR; 
Clear <= '0'; 
-- Test 2: many rounds, latched at different times
FOR i IN 1 to 120 LOOP
  Tick(5 + (i*7) MOD 23); 
  Latch <= '1'; Tick(1); Latch <= '0';
  Tick(MaxWait);
  T := Target; 
  ASSERT T <= 9 REPORT "FAIL: target out of range 0 through 9" SEVERITY ERROR; 
  IF T <= 9 THEN Seen(to_integer(T)) := true; END IF; 
  IF i = 1 THEN FirstTarget := T; END IF; 
  Held := T; 
--Test 3: Held with no Latch  
  Tick(20); 
  ASSERT Target = Held REPORT "FAIL: target changed without Latch" SEVERITY ERROR; 
END LOOP; 
-- TEST 4 : Every digit from 0 to 9 appeared: 
For d IN 0 TO 9 LOOP
    ASSERT Seen(d) REPORT "FAIL: digit never generated: " & INTEGER'IMAGE(d) SEVERITY ERROR; 
  END LOOP; 

  	-- Test 5: Clear clears target and reloads the seed, so the first round repeats
	Clear <= '1'; Tick(3);
	ASSERT Target = 0 REPORT "FAIL: target not 0 after second reset" SEVERITY ERROR;
	Clear <= '0';
	Tick(5 + (1*7) MOD 23);
	Latch <= '1'; Tick(1); Latch <= '0';
	Tick(MaxWait);
	ASSERT Target = FirstTarget REPORT "FAIL: sequence not repeatable after Clear" SEVERITY ERROR;

	-- Test 6: Clear during a pending latch wins
	Latch <= '1'; Clear <= '1'; Tick(1); Latch <= '0'; Clear <= '0';
	Tick(MaxWait);
	ASSERT Target = 0 REPORT "FAIL: Latch not ignored while Clear is high" SEVERITY ERROR;

	REPORT "targetGenerator_tb finished (no FAIL messages above means all tests passed)";
	Done <= true;
	WAIT;
END PROCESS;

END Sim;
