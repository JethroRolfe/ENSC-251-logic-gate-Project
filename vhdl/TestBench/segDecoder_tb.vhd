-- File: segDecoder_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe, Yatin Mittal
--
-- Purpose:
-- Functional verification of segDecoder.
-- Tests seven-segment display decoding for all
-- 16 hexadecimal values (0 through F) to verify
-- the correct output pattern for each digit.
--
-- Responsibility:
-- The named authors are responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, test coverage and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY segDecoder_tb IS
END segDecoder_tb;

ARCHITECTURE Sim OF segDecoder_tb IS

component segDecoder IS
Port ( D : in  unsigned( 3 downto 0 );
			 Y : out std_logic_vector( 6 downto 0 ) );
END component;

SIGNAL D : unsigned(3 downto 0) := (others => '0');
SIGNAL Y : std_logic_vector(6 downto 0);

CONSTANT ALongTime : TIME := 20 ns; --More than long enough for the change

BEGIN

DUT : segDecoder port map ( D => D, Y => Y );

STIM : PROCESS
BEGIN
 -- 0
    D <= to_unsigned(0, 4);
    wait for ALongTime;
    assert Y = "1000000" report "0 wrong" severity error;
 -- 1
    D <= to_unsigned(1, 4);
    wait for ALongTime;
    assert Y = "1111001" report "1 wrong" severity error;
 -- 2
    D <= to_unsigned(2, 4);
    wait for ALongTime;
    assert Y = "0100100" report "2 wrong" severity error;
 -- 3
    D <= to_unsigned(3, 4);
    wait for ALongTime;
    assert Y = "0110000" report "3 wrong" severity error;
 -- 4
    D <= to_unsigned(4, 4);
    wait for ALongTime;
    assert Y = "0011001" report "4 wrong" severity error;
 -- 5
    D <= to_unsigned(5, 4);
    wait for ALongTime;
    assert Y = "0010010" report "5 wrong" severity error;
 -- 6
    D <= to_unsigned(6, 4);
    wait for ALongTime;
    assert Y = "0000010" report "6 wrong" severity error;
 -- 7
    D <= to_unsigned(7, 4);
    wait for ALongTime;
    assert Y = "1111000" report "7 wrong" severity error;
 -- 8
    D <= to_unsigned(8, 4);
    wait for ALongTime;
    assert Y = "0000000" report "8 wrong" severity error;
 -- 9
    D <= to_unsigned(9, 4);
    wait for ALongTime;
    assert Y = "0011000" report "9 wrong" severity error;
 -- A
    D <= to_unsigned(10, 4);
    wait for ALongTime;
    assert Y = "0001000" report "A wrong" severity error;
 -- b
    D <= to_unsigned(11, 4);
    wait for ALongTime;
    assert Y = "0000011" report "b wrong" severity error;
 -- c
    D <= to_unsigned(12, 4);
    wait for ALongTime;
    assert Y = "0100111" report "c wrong" severity error;
 -- d
    D <= to_unsigned(13, 4);
    wait for ALongTime;
    assert Y = "0100001" report "d wrong" severity error;
 -- E
    D <= to_unsigned(14, 4);
    wait for ALongTime;
    assert Y = "0000110" report "E wrong" severity error;
 -- F
    D <= to_unsigned(15, 4);
    wait for ALongTime;
    assert Y = "0001110" report "F wrong" severity error;

    report "segDecoder_tb done: no errors above means all tests passed";
    wait for 100 ns;
    assert false report "simulation ended" severity failure;
END PROCESS;

END Sim;
