-- File: scoreCompare_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe, Yatin Mittal
--
-- Purpose:
-- Functional verification of scoreCompare.
-- Tests absolute score calculation for equal values,
-- both subtraction orders, and boundary cases
-- including 0 vs 9 and 9 vs 0.
--
-- Responsibility:
-- The named authors are responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, test coverage and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY scoreCompare_tb IS
END scoreCompare_tb;

ARCHITECTURE Sim OF scoreCompare_tb IS

component scoreCompare IS
Port ( ChoosenNumber, PausedAtNumber : in  unsigned( 3 downto 0 );
			 Score : out unsigned( 3 downto 0 ) );
END component;

SIGNAL ChoosenNumber : unsigned(3 downto 0) := (others => '0');
SIGNAL PausedAtNumber : unsigned(3 downto 0) := (others => '0');
SIGNAL Score : unsigned(3 downto 0);

CONSTANT ALongTime : TIME := 20 ns; --More than long enough for the change

BEGIN

DUT : scoreCompare port map ( ChoosenNumber => ChoosenNumber, PausedAtNumber => PausedAtNumber, Score => Score );

STIM : PROCESS
BEGIN
 -- abs(ChoosenNumber - PausedAtNumber) = 0
    ChoosenNumber <= to_unsigned(5, 4);
    PausedAtNumber <= to_unsigned(5, 4);
    wait for ALongTime;
    assert Score = 0 report "5 vs 5 should be 0" severity error;

 -- abs(8 - 3) = 3
    PausedAtNumber <= to_unsigned(8, 4);
    wait for ALongTime;
    assert Score = 3 report "5 vs 8 should be 3" severity error;

 -- abs(5-1) = 4
    PausedAtNumber <= to_unsigned(1, 4);
    wait for ALongTime;
    assert Score = 4 report "5 vs 1 should be 4" severity error;

 -- abs(0-9) = 9
    ChoosenNumber <= to_unsigned(0, 4);
    PausedAtNumber <= to_unsigned(9, 4);
    wait for ALongTime;
    assert Score = 9 report "0 vs 9 should be 9" severity error;

  --abs(9-0) = 9
    ChoosenNumber <= to_unsigned(9, 4);
    PausedAtNumber <= to_unsigned(0, 4);
    wait for ALongTime;
    assert Score = 9 report "9 vs 0 should be 9" severity error;

  --abs(3-7) = 4
    ChoosenNumber <= to_unsigned(3, 4);
    PausedAtNumber <= to_unsigned(7, 4);
    wait for ALongTime;
    assert Score = 4 report "3 vs 7 should be 4" severity error;

    ChoosenNumber <= to_unsigned(7, 4);
    PausedAtNumber <= to_unsigned(3, 4);
    wait for ALongTime;
    assert Score = 4 report "7 vs 3 should be 4" severity error;

    report "scoreCompare_tb done: no errors above means all tests passed";
    wait for 100 ns;
    assert false report "simulation ended" severity failure;
END PROCESS;

END Sim;
