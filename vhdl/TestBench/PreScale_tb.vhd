-- File: PreScale_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Functional verification of the PreScale module.
-- Verifies that output pulses occur every 2^N
-- input clock cycles.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, simulation
-- methodology, and verification results.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY PreScale_tb IS 
END PreScale_tb; 

ARCHITECTURE Sim OF PreScale_tb IS

component PreScale IS 
GENERIC (N : INTEGER := 1 ); --N can be any interger
PORT
	(
		Clkin : IN std_logic;
		Clkout : OUT std_logic
	);
END component; 

SIGNAL Clkin : std_logic := '0';
SIGNAL Clkout : std_logic;

CONSTANT ClkPeriod : TIME := 20 ns; --More than enough time
BEGIN 

DUT  : PreScale generic map (N => 4) port map ( Clkin => Clkin, Clkout => Clkout ); 

CLK : PROCESS
	BEGIN 
		Clkin <= '0'; wait for ClkPeriod/2; 
		Clkin <= '1'; wait for ClkPeriod/2;
END Process;

STIM : PROCESS							  --   Here furthest from next clock rise
	VARIABLE T1 : TIME;
	
	BEGIN									  --   __↓   __    __    __
	wait until falling_edge(Clkin); -- _|  |__|  |__|  |__|  |_

	--Begining	
	assert Clkout = '0' report "Begin wrong (Clkout /= 0)"  severity error; --Should start on 0
	 
	--Time Between Clkouts (N is hardcoded to 4) 
	wait until rising_edge(Clkout);
	T1 := now;                    --time of first tick
	wait until rising_edge(Clkout);
	assert now - T1 = ClkPeriod * 2**4 report "Prescale wrong (gap /= 2^4 clocks)" severity error; --Should be 2^4 clocks apart
	
	report "PreScale_tb done: no errors above means all tests passed";
	wait for 100 ns;
	assert false report "simulation ended" severity failure;
	
END PROCESS;
	
	

END Sim;
