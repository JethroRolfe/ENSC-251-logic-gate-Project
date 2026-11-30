-- File: wordtoHex_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe
-- Purpose: Testbench for wordtoHex. Checks that six-character words map to
--          the correct seven-segment patterns on HEX5 to HEX0 ("Start",
--          "P1", "tie", all blanks, and a single character on HEX0).
-- Responsibility: The named authors are responsible for this code
-- and can explain its design, implementation, and verification.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY wordtoHex_tb IS
END wordtoHex_tb;

ARCHITECTURE Sim OF wordtoHex_tb IS

component wordtoHex IS
Port ( mustBe6Char : in  string( 1 to 6 );
       WordOut : out std_logic_vector( 41 downto 0 ) );
END component;

SIGNAL mustBe6Char : string(1 to 6) := "      ";
SIGNAL WordOut : std_logic_vector(41 downto 0);

--Test values
CONSTANT blank     : std_logic_vector(6 downto 0)  := "1111111";
CONSTANT start     : std_logic_vector(41 downto 0) := "0010010" & "0000111" & "0001000" & "0101111" & "0000111" & blank;
                                                    --    S           t           A           r           t        blank
CONSTANT P1        : std_logic_vector(41 downto 0) := "0001100" & "1111001" & blank & blank & blank & blank;
                                                    --    P           1
CONSTANT tie       : std_logic_vector(41 downto 0) := "0000111" & "1001111" & "0000110" & blank & blank & blank;
                                                    --    t           I           E
CONSTANT allblanks : std_logic_vector(41 downto 0) := blank & blank & blank & blank & blank & blank;
CONSTANT AlastHex  : std_logic_vector(41 downto 0) := blank & blank & blank & blank & blank & "0001000";
                                                    --                                         A on last HEX
CONSTANT ALongTime : TIME := 20 ns; -- More than long enough for the change

BEGIN

DUT : wordtoHex port map ( mustBe6Char => mustBe6Char, WordOut => WordOut );

STIM : PROCESS
BEGIN
 -- Start
    mustBe6Char <= "Start ";
    wait for ALongTime;
    assert WordOut = start report "Start wrong" severity error;
 -- P1
    mustBe6Char <= "P1    ";
    wait for ALongTime;
    assert WordOut = P1 report "P1 wrong" severity error;
 -- tie
    mustBe6Char <= "tie   ";
    wait for ALongTime;
    assert WordOut = tie report "tie wrong" severity error;
 -- blank
    mustBe6Char <= "      ";
    wait for ALongTime;
    assert WordOut = allblanks report "allblanks wrong" severity error;
 -- A
    mustBe6Char <= "     A";
    wait for ALongTime;
    assert WordOut = AlastHex report "AlastHex wrong" severity error;

    report "wordtoHex_tb done: no errors above means all tests passed";

    wait for 100 ns;
    assert false report "simulation ended" severity failure;
END PROCESS;

END Sim;
