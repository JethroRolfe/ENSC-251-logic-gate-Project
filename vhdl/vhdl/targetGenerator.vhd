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

CONSTANT Seed : std_logic_vector(15 downto 0) := x"ACE1"; 

SIGNAL LfsrReg : std_logic_vector(15 downto 0) := Seed;
SIGNAL TargetReg : unsigned(3 downto 0) := (OTHERS => '0'); 
SIGNAL Pending : std_logic := '0';   --a latch arroved but was 10 through 15.
SIGNAL Feedback : std_logic;
SIGNAL Candidate : unsigned(3 downto 0); 

BEGIN 

Feedback <= LfsrReg(15) XOR LfsrReg(14) XOR LfsrReg(12) XOR LfsrReg(3);
Candidate <= unsigned(LfsrReg(3 downto 0));

PROCESS (Clkin)
BEGIN 

IF rising_edge(Clkin) THEN
IF Clear = '1' THEN 
LfsrReg <= Seed; 
TargetReg <= (OTHERS => '0');
Pending <= '0'; 
ELSE 

IF LfsrReg = x"0000" THEN 
LfsrReg <= Seed; 
ELSE 
LfsrReg <= LfsrReg(14 downto 0) & Feedback;
END IF; 

IF Latch = '1' OR Pending = '1' THEN 
IF Candidate <= 9 THEN 
TargetReg <= Candidate; 
Pending <= '0';
ELSE 
Pending <= '1';
END IF;
END IF;

END IF;
END IF; 
END PROCESS; 

Target <= TargetReg; 

END Behavior; 
  
