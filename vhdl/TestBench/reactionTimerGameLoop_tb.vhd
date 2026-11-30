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

CONSTANT zero  : std_logic_vector(6 downto 0) := "1000000";
CONSTANT one   : std_logic_vector(6 downto 0) := "1111001";
CONSTANT two   : std_logic_vector(6 downto 0) := "0100100";
CONSTANT three : std_logic_vector(6 downto 0) := "0110000";
CONSTANT four  : std_logic_vector(6 downto 0) := "0011001";
CONSTANT five  : std_logic_vector(6 downto 0) := "0010010";
CONSTANT six   : std_logic_vector(6 downto 0) := "0000010";
CONSTANT seven : std_logic_vector(6 downto 0) := "1111000";
CONSTANT eight : std_logic_vector(6 downto 0) := "0000000";
CONSTANT nine  : std_logic_vector(6 downto 0) := "0011000";

CONSTANT s     : std_logic_vector(6 downto 0) := "0010010";
CONSTANT t     : std_logic_vector(6 downto 0) := "0000111";
CONSTANT a     : std_logic_vector(6 downto 0) := "0001000";
CONSTANT r     : std_logic_vector(6 downto 0) := "0101111";
CONSTANT p     : std_logic_vector(6 downto 0) := "0001100";
CONSTANT i     : std_logic_vector(6 downto 0) := "1001111";
CONSTANT e     : std_logic_vector(6 downto 0) := "0000110";
CONSTANT blank : std_logic_vector(6 downto 0) := "1111111";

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



--P1 stops exactly on the target
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
wait until HexOut(6 downto 0) = HexOut(20 downto 14);
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut(6 downto 0) = zero report "P1 on target wrong (score /= 0)" severity error; --Should be 0
assert HexOut(41 downto 28) = p & one report "P1 on target wrong (no P1 label)" severity error; --Should show P1


--Stop and Soft Reset together
KEY <= "1011"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut = p & one & blank & blank & blank & blank report "Soft reset in P1 score wrong (not P1 ready)" severity error; --Should be P1 ready
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*40;
KEY <= "1010"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut = p & one & blank & blank & blank & blank report "Stop and soft reset wrong (soft reset should win)" severity error; --Should be back to P1 ready
assert LEDR(8) = '1' report "Stop and soft reset wrong (P1 LED off)" severity error; --Should be P1


--Stop with a tick
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
wait until HexOut(6 downto 0) = HexOut(20 downto 14);
wait for ClkPeriod*11 + ClkPeriod/2;
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut(6 downto 0) = zero report "Stop with tick wrong (took the next digit)" severity error; --Should keep the shown digit (score 0)


--Stop and Hard Reset together
KEY <= "1011"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*40;
KEY <= "0110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut = s & t & a & r & t & blank report "Stop and hard reset wrong (not StArt)" severity error; --Should be StArt
assert LEDR = "0100000001" report "Stop and hard reset wrong (LEDR)" severity error; --Should be P1 and speed 001


--Start and Hard Reset together
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "0101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut = s & t & a & r & t & blank report "Start and hard reset wrong (not StArt)" severity error; --Should be StArt
assert LEDR = "0100000001" report "Start and hard reset wrong (LEDR)" severity error; --Should be P1 and speed 001


--Soft Reset in Player 2 turn
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
wait until HexOut(6 downto 0) = HexOut(20 downto 14);
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*40;
KEY <= "1011"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut = p & two & blank & blank & blank & blank report "Soft reset P2 wrong (not P2 ready)" severity error; --Should be P2 ready
assert LEDR(9) = '1' report "Soft reset P2 wrong (P2 LED off)" severity error; --Should be P2
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*40;
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
IF HexOut(41 downto 28) /= p & one THEN wait until HexOut(41 downto 28) = p & one; END IF;
assert HexOut(6 downto 0) = zero report "Soft reset P2 wrong (P1 score changed)" severity error; --Should keep P1 score 0


--Hard Reset mid game
KEY <= "0111"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut = s & t & a & r & t & blank report "Hard reset mid game wrong (not StArt)" severity error; --Should be StArt
assert LEDR = "0100000001" report "Hard reset mid game wrong (LEDR)" severity error; --Should be P1 and speed 001



--P1 win
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
wait until HexOut(6 downto 0) = HexOut(20 downto 14);
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
wait until HexOut(6 downto 0) /= HexOut(20 downto 14);
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut(41 downto 28) = p & one report "P1 win wrong (winner not P1)" severity error; --Should show P1


--P2 win
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
wait until HexOut(6 downto 0) /= HexOut(20 downto 14);
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
wait until HexOut(6 downto 0) = HexOut(20 downto 14);
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut(41 downto 28) = p & two report "P2 win wrong (winner not P2)" severity error; --Should show P2


--Tie
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
wait until HexOut(6 downto 0) = HexOut(20 downto 14);
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
wait until HexOut(6 downto 0) = HexOut(20 downto 14);
KEY <= "1110"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut(41 downto 21) = t & i & e report "Tie wrong (not tIE)" severity error; --Should show tIE


--Held Start
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*20;
KEY <= "1101"; wait for ClkPeriod*200; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut(20 downto 14) /= blank report "Held start wrong (did not go to Target)" severity error; --Should show target
assert HexOut(6 downto 0) = blank report "Held start wrong (went past Target)" severity error; --Should not be Run


--Held Stop
KEY <= "1101"; wait for ClkPeriod*12; KEY <= "1111"; wait for ClkPeriod*40;
KEY <= "1110"; wait for ClkPeriod*200; KEY <= "1111"; wait for ClkPeriod*20;
assert HexOut(41 downto 28) = p & one report "Held stop wrong (not P1 score)" severity error; --Should show P1 score
assert HexOut(20 downto 14) = blank report "Held stop wrong (still running)" severity error; --Should be score, no target
wait for ClkPeriod*100;
assert HexOut(20 downto 14) = blank and LEDR(8) = '1' report "Held stop wrong (moved on)" severity error; --Should stay on P1 score


-- End
report "reactionTimerGameLoop_tb passed";

wait for 100 ns;

assert false
report "Simulation Finished"
severity failure;

END PROCESS;

END Sim;
