-- File: selectSpeed_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe, Yatin Mittal
--
-- Purpose:
-- Functional verification of selectSpeed.
-- Tests all eight switch input combinations (000–111),
-- verifies Easy, Medium and Hard speed selection,
-- checks seven-segment display outputs, and verifies
-- the timing intervals between clock enable ticks
-- for all three difficulty levels.
--
-- Responsibility:
-- The named authors are responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, test coverage and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY selectSpeed_tb IS 
END selectSpeed_tb; 

ARCHITECTURE Sim OF selectSpeed_tb IS

component selectSpeed IS 
Port ( SeletedSpeed : in  std_logic_vector( 2 downto 0 );
			 Clkin : in std_logic;
			 toHex : out std_logic_vector( 41 downto 0 );
			 Clkout : out std_logic );
END component; 

SIGNAL SeletedSpeed : std_logic_vector(2 downto 0) := (others => '0');
SIGNAL Clkin : std_logic := '0';
SIGNAL toHex : std_logic_vector(41 downto 0);
SIGNAL Clkout : std_logic;

--Test SIGNAL
CONSTANT blank : std_logic_vector(6 downto 0) := "1111111";
SIGNAL EZ : std_logic_vector(41 downto 0) := "0000110" & "0100100" & blank & blank & blank & blank;
                                            --    E           Z
SIGNAL MED : std_logic_vector(41 downto 0) := "1101010" & "0000110" & "0100001" & blank & blank & blank;
                                            --    M           E           D
SIGNAL HARD : std_logic_vector(41 downto 0) := "0001001" & "0001000" & "0101111" & "0100001" & blank & blank;
                                            --    H           A           r           D

CONSTANT ClkPeriod : Time := 20 ns; --More than enough time
BEGIN 

DUT : selectSpeed port map ( SeletedSpeed => SeletedSpeed, Clkin => Clkin, toHex => toHex, Clkout => Clkout ); 

CLK : PROCESS
	BEGIN 
		Clkin <= '0'; wait for ClkPeriod/2; 
		Clkin <= '1'; wait for ClkPeriod/2;
END Process;

STIM : PROCESS							  --   Here furthest from next clock rise
	VARIABLE T1 : TIME;
	BEGIN									  --   __↓   __    __    __
	wait until falling_edge(Clkin); -- _|  |__|  |__|  |__|  |_

	 --SeletedSpeed is only input
	 --Begining	
	assert SeletedSpeed = "000" report "Start wrong (SeletedSpeed should start at 000)" severity error; --SeletedSpeed should start on 0
	
	--000
	SeletedSpeed <= "000";
	wait for ClkPeriod;
	assert Clkout = '0' report "000 wrong (Clkout /= 0)" severity error; --Should stay on 0 (no tick yet)
	assert toHex = EZ report "000 wrong (/= EZ)" severity error; --Should stay EZ (starts on EZ, 000 is invalid)

	--001
	SeletedSpeed <= "001";
	wait for ClkPeriod;
	assert toHex = EZ report "001 wrong (/= EZ)" severity error; --Should be EZ

	--010
	SeletedSpeed <= "010";
	wait for ClkPeriod;
	assert toHex = MED report "010 wrong (/= MED)" severity error; --Should be MED

	--011
	SeletedSpeed <= "011";
	wait for ClkPeriod;
	assert toHex = MED report "011 wrong (/= MED)" severity error; --Should keep MED (invalid keeps last)

	--100
	SeletedSpeed <= "100";
	wait for ClkPeriod;
	assert toHex = HARD report "100 wrong (/= HARD)" severity error; --Should be HARD

	--101
	SeletedSpeed <= "101";
	wait for ClkPeriod;
	assert toHex = HARD report "101 wrong (/= HARD)" severity error; --Should keep HARD (invalid keeps last)

	--110
	SeletedSpeed <= "110";
	wait for ClkPeriod;
	assert toHex = HARD report "110 wrong (/= HARD)" severity error; --Should keep HARD (invalid keeps last)

	--111
	SeletedSpeed <= "111";
	wait for ClkPeriod;
	assert toHex = HARD report "111 wrong (/= HARD)" severity error; --Should keep HARD (invalid keeps last)

	
	--Time is as expected
	--HARD tick timing
	SeletedSpeed <= "100";
	wait until rising_edge(Clkout);
	T1 := now;                    --time of first tick
	wait until rising_edge(Clkout);
	assert now - T1 = ClkPeriod * 2**23 report "HARD tick wrong (gap /= 2^23 clocks)" severity error; --Should be 2^23 clocks apart
	
	--MED tick timing
	SeletedSpeed <= "010";
	wait until rising_edge(Clkout);
	T1 := now;                    --time of first tick
	wait until rising_edge(Clkout);
	assert now - T1 = ClkPeriod * 2**24 report "HARD tick wrong (gap /= 2^23 clocks)" severity error; --Should be 2^24 clocks apart
	
	--EZ tick timing
	SeletedSpeed <= "001";
	wait until rising_edge(Clkout);
	T1 := now;                    --time of first tick
	wait until rising_edge(Clkout);
	assert now - T1 = ClkPeriod * 2**25 report "HARD tick wrong (gap /= 2^23 clocks)" severity error; --Should be 2^25 clocks apart
	

	report "selectSpeed_tb done: no errors above means all tests passed";
	wait for 100 ns;
	assert false report "simulation ended" severity failure;
	
END PROCESS;
	
	

END Sim;
