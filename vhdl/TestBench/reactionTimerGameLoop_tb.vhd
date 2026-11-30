-- File: reactionTimerGameLoop_tb.vhd
-- Group: 35
-- Authors: Jethro Rolfe
-- Purpose: Testbench for reactionTimerGameLoop: checks the game displays and LEDs for the inputs
LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY reactionTimerGameLoop_tb IS 
END reactionTimerGameLoop_tb; 

ARCHITECTURE Sim OF reactionTimerGameLoop_tb IS

component reactionTimerGameLoop IS 
GENERIC (EzN : INTEGER := 25; --Compare screen speed, 2^25 / 50 MHz (same as Ez)
			MedN : INTEGER := 24;
			HardN : INTEGER := 23;
			DebounceN : INTEGER := 20 );
PORT
	(
		Clkin : IN std_logic;
		KEY : IN std_logic_vector(3 downto 0); --KEY0 Stop, KEY1 Start/Next, KEY3 Hard Reset (active low)
		SW : IN std_logic_vector(2 downto 0); --001 Ez, 010 Med, 100 Hard
		HexOut : OUT std_logic_vector(41 downto 0); --HEX5 is 41 downto 35 ... HEX0 is 6 downto 0
		LEDR : OUT std_logic_vector(9 downto 0) --All red LEDs
	);
END component; 

SIGNAL Clkin : std_logic := '0';															 --   /\_/\		--
SIGNAL KEY : std_logic_vector(3 downto 0) := (others => '1');    				--   ( o.o ) 	 --
SIGNAL SW : std_logic_vector(2 downto 0) := (others => '0');     			  --     > ^ <	  	--
SIGNAL HexOut : std_logic_vector(41 downto 0) := (others => '0');          --    /   \	 	--
SIGNAL LEDR : std_logic_vector(9 downto 0)  := (others => '0');            --   (_____)  --

--Test SIGNALs
SIGNAL count : unsigned (2 + 4 downto 0) :=(others =>'0');
                  --   SW   KEY
SIGNAL INPUTS  : std_logic_vector(2 + 4 downto 0) := "0001111"; -- same as above

	CONSTANT s        : std_logic_vector(6 downto 0) := "0010010"; --S
	CONSTANT t        : std_logic_vector(6 downto 0) := "0000111"; --t
	CONSTANT a        : std_logic_vector(6 downto 0) := "0001000"; --A
	CONSTANT r        : std_logic_vector(6 downto 0) := "0101111"; --r
	CONSTANT e        : std_logic_vector(6 downto 0) := "0000110"; --E
	CONSTANT z        : std_logic_vector(6 downto 0) := "0100100"; --Z
	CONSTANT m        : std_logic_vector(6 downto 0) := "1101010"; --M
	CONSTANT d        : std_logic_vector(6 downto 0) := "0100001"; --d
	CONSTANT p        : std_logic_vector(6 downto 0) := "0001100"; --P
	CONSTANT one      : std_logic_vector(6 downto 0) := "1111001"; --1
	CONSTANT two      : std_logic_vector(6 downto 0) := "0100100"; --2
	CONSTANT i        : std_logic_vector(6 downto 0) := "1001111"; --I
	CONSTANT zero     : std_logic_vector(6 downto 0) := "1000000"; --0
	CONSTANT blank    : std_logic_vector(6 downto 0) := "1111111"; 
	CONSTANT dontCare : std_logic_vector(6 downto 0) := "-------";

	--                                                   HEX5   & HEX4  & HEX3  & HEX2  & HEX1  & HEX0  &   LEDR
	CONSTANT start     : std_logic_vector(51 downto 0) := s     &  t    &  a    &  r    &  t    & blank    & "0100000001";
	CONSTANT setupEZ   : std_logic_vector(51 downto 0) := e     &  z    & blank & blank & blank & blank    & "0100000001";
	CONSTANT badSW     : std_logic_vector(51 downto 0) := s     &  t    &  a    &  r    &  t    & blank    & "0110000011";
	CONSTANT setupMED  : std_logic_vector(51 downto 0) := m     &  e    &  d    & blank & blank & blank    & "0100000010";
	CONSTANT p1Ready   : std_logic_vector(51 downto 0) := p     & one   & blank & blank & blank & blank    & "0100000010";
	CONSTANT p1Target  : std_logic_vector(51 downto 0) := p     & one   & blank & dontCare & blank & blank    & "0100000010";
	CONSTANT p1Run     : std_logic_vector(51 downto 0) := p     & one   & blank & dontCare & blank & zero     & "0100000010";
	CONSTANT p1Score   : std_logic_vector(51 downto 0) := p     & one   & blank & blank & blank & dontCare & "0100000010";
	CONSTANT p2Ready   : std_logic_vector(51 downto 0) := p     & two   & blank & blank & blank & blank    & "1000000010";
	CONSTANT p2Target  : std_logic_vector(51 downto 0) := p     & two   & blank & dontCare & blank & blank    & "1000000010";
	CONSTANT p2Run     : std_logic_vector(51 downto 0) := p     & two   & blank & dontCare & blank & zero     & "1000000010";
	CONSTANT p2Score   : std_logic_vector(51 downto 0) := p     & two   & blank & blank & blank & dontCare & "1000000010";
	CONSTANT compareP1 : std_logic_vector(51 downto 0) := p     & one   & blank & blank & blank & dontCare & "0000000010";
	CONSTANT winnerTie : std_logic_vector(51 downto 0) := t     & i     & e     & blank & blank & blank    & "0000000010";
	CONSTANT backStart : std_logic_vector(51 downto 0) := s     & t     & a     & r     & t     & blank    & "0100000010";


CONSTANT ClkPeriod : Time := 20 ns; --More than enough time
BEGIN 

DUT : reactionTimerGameLoop generic map ( EzN => 10, MedN => 9, HardN => 8, DebounceN => 1 ) port map ( Clkin => Clkin, KEY => KEY, SW => SW, HexOut => HexOut, LEDR => LEDR ); 

CLK : PROCESS
	BEGIN
		Clkin <= '0'; wait for ClkPeriod/2;
		Clkin <= '1'; wait for ClkPeriod/2;
END Process;

SW <= INPUTS(6 downto 4);  
KEY <= INPUTS(3 downto 0); 

STIM : PROCESS							  --   Here furthest from next clock rise
	BEGIN									  --   __↓   __    __    __
	wait until falling_edge(Clkin); -- _|  |__|  |__|  |__|  |_

	--Brute force
	assert count = 0 report "start failed, count not on 0" severity error; --count must start at 0

	loop
		INPUTS <= std_logic_vector(count); 
		wait for ClkPeriod*8;

		IF INPUTS = "0011111" THEN
			assert HexOut & LEDR = start report "Start wrong" severity error; --Should show StArt
		
		
		ELSIF INPUTS = "0011101" THEN
			assert HexOut & LEDR = setupEZ report "Setup EZ wrong" severity error; --Should flash EZ
		
		
		ELSIF INPUTS = "0111111" THEN
			assert HexOut & LEDR = badSW report "Bad SW wrong" severity error; --Should show StArt, LEDR7 on (011 not valid)
		
		
		ELSIF INPUTS = "0111101" THEN
			assert HexOut & LEDR = badSW report "Bad SW start wrong" severity error; --Should not move on (011 not valid)
		
		
		ELSIF INPUTS = "0101111" THEN
			assert HexOut & LEDR = setupMED report "Setup MED wrong" severity error; --Should flash MED
		
		
		ELSIF INPUTS = "0101101" THEN
			assert HexOut & LEDR = p1Ready report "Start press wrong" severity error; --Should show P1
		
		
		ELSIF INPUTS = "0101110" THEN
			assert HexOut(41 downto 7) = p1Score(51 downto 17) and LEDR = p1Score(9 downto 0) report "Stop press wrong" severity error; --Should show P1 score (HEX0 not checked)
																	     --Leave out 16 to 8
		
		ELSIF INPUTS = "0100111" THEN
			assert HexOut & LEDR = start report "Hard reset wrong" severity error; --Should show StArt
		
		
		END IF;

		count <= count + 1;
		wait for ClkPeriod;
		exit when count = 0;   --stop when count flips 1111111 -> 0000000
	end loop;

	report "reactionTimerGameLoop_tb done: no errors above means all tests passed";
	wait for 100 ns;
	assert false report "simulation ended" severity failure;
END PROCESS;

END Sim;
