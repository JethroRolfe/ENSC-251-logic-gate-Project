-- File: stringToHex_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe
-- Purpose: Testbench for stringToHex. Checks the characters the game
--          displays (S, t, A, r, P, 1, 2, I, E, Z, M, D, H), that lowercase
--          matches uppercase, and that a space and an unknown character
--          give a blank display.
-- Responsibility: The named authors are responsible for this code
-- and can explain its design, implementation, and verification.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY stringToHex_tb IS
END stringToHex_tb;

ARCHITECTURE Sim OF stringToHex_tb IS

component stringToHex IS
Port ( char : in  string( 1 to 1 );
			 Y : out std_logic_vector( 6 downto 0 ) );
END component;

SIGNAL char : string(1 to 1) := " ";
SIGNAL Y : std_logic_vector(6 downto 0);

CONSTANT blank : std_logic_vector(6 downto 0) := "1111111";
CONSTANT ALongTime : TIME := 20 ns; --More than long enough for the change

BEGIN

DUT : stringToHex port map ( char => char, Y => Y );

STIM : PROCESS
BEGIN
 -- letters in "StArt"
    char <= "S";
    wait for ALongTime;
    assert Y = "0010010" report "S wrong" severity error;

    char <= "t";
    wait for ALongTime;
    assert Y = "0000111" report "t wrong" severity error;

    char <= "A";
    wait for ALongTime;
    assert Y = "0001000" report "A wrong" severity error;

    char <= "r";
    wait for ALongTime;
    assert Y = "0101111" report "r wrong" severity error;
 -- letters in "P1" / "P2"
    char <= "P";
    wait for ALongTime;
    assert Y = "0001100" report "P wrong" severity error;

    char <= "1";
    wait for ALongTime;
    assert Y = "1111001" report "1 wrong" severity error;

    char <= "2";
    wait for ALongTime;
    assert Y = "0100100" report "2 wrong" severity error;
 -- letters in "tIE"
    char <= "I";
    wait for ALongTime;
    assert Y = "1001111" report "I wrong" severity error;

    char <= "E";
    wait for ALongTime;
    assert Y = "0000110" report "E wrong" severity error;
 -- letters in "EZ", "MED", "HARD"
    char <= "Z";
    wait for ALongTime;
    assert Y = "0100100" report "Z wrong" severity error;

    char <= "M";
    wait for ALongTime;
    assert Y = "1101010" report "M wrong" severity error;

    char <= "D";
    wait for ALongTime;
    assert Y = "0100001" report "D wrong" severity error;

    char <= "H";
    wait for ALongTime;
    assert Y = "0001001" report "H wrong" severity error;
 -- lowercase is the same as uppercase
    char <= "a";
    wait for ALongTime;
    assert Y = "0001000" report "a should match A" severity error;

    char <= "s";
    wait for ALongTime;
    assert Y = "0010010" report "s should match S" severity error;
 -- space
    char <= " ";
    wait for ALongTime;
    assert Y = blank report "space should be blank" severity error;
 -- character not in the table
    char <= "?";
    wait for ALongTime;
    assert Y = blank report "? should be blank" severity error;

    report "stringToHex_tb done: no errors above means all tests passed";
    wait for 100 ns;
    assert false report "simulation ended" severity failure;
END PROCESS;

END Sim;
