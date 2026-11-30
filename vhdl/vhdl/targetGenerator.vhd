-- File: targetGenerator.vhd
-- Group: 35
-- Authors: Yatin Mittal, Jethro Rolfe
--
-- Purpose:
-- Generates a pseudo-random target digit from 0 to 9
-- using a 16-bit Linear Feedback Shift Register (LFSR).
-- A new target is latched when requested by the game FSM.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, verification
-- and testing.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY targetGenerator IS 
PORT (  
        Clkin : IN std_logic;   --main 50 MHz clock
        Clear : IN std_logic;   --reload seed, target = 0 
        Latch : IN std_logic;   --one clock pulse to get a new target
        Target : OUT unsigned(3 downto 0)   --latched target digit from 0 to 9 
  );
END targetGenerator;

ARCHITECTURE Behavior OF targetGenerator IS 

CONSTANT Seed : std_logic_vector(15 downto 0) := x"ACE1"; -- starting value of LFSR to prevent lock up (all 0) 

SIGNAL LfsrReg : std_logic_vector(15 downto 0) := Seed;
SIGNAL TargetReg : unsigned(3 downto 0) := (OTHERS => '0'); -- saved target digit
SIGNAL Pending : std_logic := '0';   --a latch arroved but was 10 through 15.
SIGNAL Feedback : std_logic; -- new bit that enters the register 
SIGNAL Candidate : unsigned(3 downto 0); -- 4 bits of the lfsr, possible target

BEGIN 

Feedback <= LfsrReg(15) XOR LfsrReg(14) XOR LfsrReg(12) XOR LfsrReg(3);
Candidate <= unsigned(LfsrReg(3 downto 0));

PROCESS (Clkin)
BEGIN 

-- Hard reset, highest priority. reload the seed, new target 
IF rising_edge(Clkin) THEN
IF Clear = '1' THEN 
LfsrReg <= Seed; 
TargetReg <= (OTHERS => '0');
Pending <= '0'; 
ELSE 

-- safety guard to prevent it from going to all 0s
IF LfsrReg = x"0000" THEN 
LfsrReg <= Seed; 
ELSE 
LfsrReg <= LfsrReg(14 downto 0) & Feedback; -- drop the 15th bit, move the others up 
END IF; 
--capture a target or keep looking 
IF Latch = '1' OR Pending = '1' THEN 
IF Candidate <= 9 THEN 
TargetReg <= Candidate; -- valid digit 
Pending <= '0';
ELSE 
Pending <= '1'; -- reject since its 10 - 15
END IF;
END IF;

END IF;
END IF; 
END PROCESS; 

Target <= TargetReg; -- send the digit to target reg 

END Behavior; 
  
