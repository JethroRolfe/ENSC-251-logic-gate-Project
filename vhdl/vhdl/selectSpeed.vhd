-- File: selectSpeed.vhd
-- Group: 35
-- Authors: Jethro Rolfe
--
-- Purpose:
-- Selects the game speed (EZ, MED or HARD),
-- generates the corresponding timing pulse,
-- and provides the speed label for display.
--
-- Responsibility:
-- The named author is responsible for this code and
-- can explain its design, implementation, verification
-- and testing.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY selectSpeed is
	GENERIC ( EzN : INTEGER := 25;
				 MedN : INTEGER := 24;
				 HardN : INTEGER := 23 );
	Port ( SeletedSpeed : in  std_logic_vector( 2 downto 0 );
			 Clkin : in std_logic;
			 toHex : out std_logic_vector( 41 downto 0 );
			 Clkout : out std_logic );
END selectSpeed;

ARCHITECTURE Behaviour OF selectSpeed IS

TYPE SpeedType	IS (EZ,MED,HARD);
SIGNAL Speed : SpeedType := EZ; --starts on the slowest

SIGNAL hardclk : std_logic; -- fastest clock
SIGNAL medclk : std_logic; -- middle clock
SIGNAL ezclk : std_logic; -- slowest clock
SIGNAL stringOut : string(1 to 6); -- 


component PreScale is 
GENERIC (N : INTEGER := 1 );
PORT
	(
		Clkin : IN std_logic;
		Clkout : OUT std_logic
	);
END component;

component wordtoHex is 
	Port ( mustBe6Char : in  string( 1 to 6 );
			  WordOut : out std_logic_vector( 41 downto 0 ) );
END component;
BEGIN

PS0 : PreScale generic map (N => HardN) port map  (Clkin => Clkin, Clkout => hardclk); --Hard 2^24 / 50 MHz = ~3 Hz
PS1 : PreScale generic map (N => MedN) port map  (Clkin => Clkin, Clkout => medclk); --Med 2^25 / 50 Mhz = ~1.5 Hz
PS2 : PreScale generic map (N => EzN) port map  (Clkin => Clkin, Clkout => ezclk); --Ez 2^26 / 50 Mhz = ~0.75 Hz
WTH : wordtoHex port map ( mustBe6Char => stringOut, WordOut => toHex);

PROCESS (Clkin)
BEGIN
IF rising_edge(Clkin) THEN

-- How we change cases:
CASE SeletedSpeed IS
	 WHEN "001" => Speed <= EZ; --Input (SW) is 001
	 WHEN "010" => Speed <= MED; --Input (SW) is 010
	 WHEN "100" => Speed <= HARD; --Input (SW) is 100
	 WHEN others =>  Speed <= Speed;
END CASE;
END IF;
END PROCESS;

-- Each Case Does:
PROCESS (Speed, ezclk, medclk, hardclk)
BEGIN
	CASE Speed IS
		WHEN EZ =>
						stringOut <= "EZ    "; Clkout <= ezclk; --Print Ez, and set clock to Ez
		WHEN MED =>
						stringOut <= "MED   "; Clkout <= medclk; --Print MED, and set clock to MED
		WHEN HARD =>
						stringOut <= "HARD  "; Clkout <= hardclk; --Print HARD, and set clock to HARD
END CASE;
END PROCESS;

END Behaviour;
