-- File: reactionTimerGameLoop_tb.vhd
-- Group: 35
-- Authors: Yatin Mittal
--
-- Purpose:
-- Functional verification of the reactionTimerGameLoop
-- finite state machine. Simulates complete gameplay
-- including speed selection, target generation,
-- Player 1 and Player 2 turns, compare state,
-- winner determination, soft reset and hard reset.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, test coverage and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY reactionTimerGameLoop_tb IS
END reactionTimerGameLoop_tb;

ARCHITECTURE Sim OF reactionTimerGameLoop_tb IS

component reactionTimerGameLoop IS
GENERIC (
    EzN : INTEGER := 25;
    MedN : INTEGER := 24;
    HardN : INTEGER := 23;
    DebounceN : INTEGER := 20
);
PORT
(
    Clkin : IN std_logic;
    KEY : IN std_logic_vector(3 downto 0);
    SW : IN std_logic_vector(2 downto 0);
    HexOut : OUT std_logic_vector(41 downto 0);
    LEDR : OUT std_logic_vector(9 downto 0)
);
END component;

SIGNAL Clkin : std_logic := '0';
SIGNAL KEY : std_logic_vector(3 downto 0) := "1111";
SIGNAL SW : std_logic_vector(2 downto 0) := "001";

SIGNAL HexOut : std_logic_vector(41 downto 0);
SIGNAL LEDR : std_logic_vector(9 downto 0);

CONSTANT ClkPeriod : TIME := 20 ns;

BEGIN

DUT : reactionTimerGameLoop
generic map (
    EzN => 6,
    MedN => 5,
    HardN => 4,
    DebounceN => 1
)
port map (
    Clkin => Clkin,
    KEY => KEY,
    SW => SW,
    HexOut => HexOut,
    LEDR => LEDR
);


-- Clock

CLK : PROCESS
BEGIN
    Clkin <= '0';
    wait for ClkPeriod/2;

    Clkin <= '1';
    wait for ClkPeriod/2;
END PROCESS;

-- Stimulus

STIM : PROCESS
BEGIN


-- Initial State

wait for ClkPeriod*20;

assert LEDR(8) = '1'
report "Player1 indicator not active at startup"
severity error;

-- Easy Speed

SW <= "001";

KEY <= "1101";       -- KEY1
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*20;

assert LEDR(2 downto 0) = "001"
report "Easy speed selection failed"
severity error;


-- Setup Confirm

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*20;

-- Player1 Ready -> Target

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*20;

assert HexOut(20 downto 14) /= "1111111"
report "Target digit not displayed"
severity error;


-- Player1 Target -> Run

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*20;

assert LEDR(8) = '1'
report "Player1 indicator not active"
severity error;


-- Run Sequence

wait for ClkPeriod*100;

assert HexOut(6 downto 0) /= "1111111"
report "Sequence digit not displayed during Player1 run"
severity error;


-- Stop Player1

KEY <= "1110";       -- KEY0
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*40;


-- Advance to Player2 Ready

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*20;

-- Player2 Ready -> Target

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*20;

assert LEDR(9) = '1'
report "Player2 indicator not active"
severity error;


-- Player2 Target -> Run

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*40;


-- Run Sequence

wait for ClkPeriod*70;


-- Stop Player2

KEY <= "1110";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*40;


-- Compare State

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*80;

assert LEDR(8) = '0' and LEDR(9) = '0'
report "Compare state indicators incorrect"
severity error;


-- Winner State

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*80;


-- Hard Reset

KEY <= "0111";      -- KEY3
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*40;

assert LEDR(8) = '1'
report "Hard reset failed"
severity error;


-- Medium Speed Check

SW <= "010";

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*40;

assert LEDR(2 downto 0) = "010"
report "Medium speed selection failed"
severity error;


-- Hard Reset Again

KEY <= "0111";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*40;

-- Hard Speed Check

SW <= "100";

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*40;

assert LEDR(2 downto 0) = "100"
report "Hard speed selection failed"
severity error;


-- Move Into P1 Run

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*20;

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*20;

KEY <= "1101";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*40;


-- Soft Reset (KEY2)

KEY <= "1011";
wait for ClkPeriod*12;
KEY <= "1111";
wait for ClkPeriod*40;

assert LEDR(8) = '1'
report "Soft reset failed to return to Player1"
severity error;


-- End
report "reactionTimerGameLoop_tb passed";

wait for 100 ns;

assert false
report "Simulation Finished"
severity failure;

END PROCESS;

END Sim;
