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
SIGNAL Speed : SpeedType := EZ;

SIGNAL hardclk : std_logic;
SIGNAL medclk : std_logic;
SIGNAL ezclk : std_logic;
SIGNAL stringOut : string(1 to 6);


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

PS0 : PreScale generic map (N => HardN) port map  (Clkin => Clkin, Clkout => hardclk); --Hard 2^26 / 50 MHz
PS1 : PreScale generic map (N => MedN) port map  (Clkin => Clkin, Clkout => medclk); --Med double the time of hard
PS2 : PreScale generic map (N => EzN) port map  (Clkin => Clkin, Clkout => ezclk); --Ez double the time of Med
WTH : wordtoHex port map ( mustBe6Char => stringOut, WordOut => toHex);

PROCESS (Clkin)
BEGIN
IF rising_edge(Clkin) THEN
CASE SeletedSpeed IS
	 WHEN "001" => Speed <= EZ;
	 WHEN "010" => Speed <= MED;
	 WHEN "100" => Speed <= HARD;
	 WHEN others =>  Speed <= Speed;
END CASE;
END IF;
END PROCESS;

-- Each Case Does:
PROCESS (Speed, ezclk, medclk, hardclk)
BEGIN
	CASE Speed IS
		WHEN EZ =>
						stringOut <= "EZ    "; Clkout <= ezclk;
		WHEN MED =>
						stringOut <= "MED   "; Clkout <= medclk;
		WHEN HARD =>
						stringOut <= "HARD  "; Clkout <= hardclk;
END CASE;
END PROCESS;

END Behaviour;
