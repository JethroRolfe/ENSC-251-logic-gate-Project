-- File: reactionTimerGameLoop.vhd
-- Group: 35
-- Authors: Jethro Rolfe
-- Purpose: Main game FSM. Handles setup (speed selection), both player
--          turns, target latching, scoring, Soft and Hard Reset, and the
--          HEX and LED display. Instantiates the debouncers, prescalers,
--          sequence counter, result registers, score comparators and
--          target generator.
-- Responsibility: The named authors are responsible for this code
-- and can explain its design, implementation, and verification.

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY reactionTimerGameLoop  IS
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
		LEDR : OUT std_logic_vector(9 downto 0)
	);
END reactionTimerGameLoop;

ARCHITECTURE Behavior OF reactionTimerGameLoop IS

TYPE StateType IS (Start, SetupFlashing, SetupConfirm,
	Player1_Ready, Player1_Target, Player1_Run, Player1_Score,
	Player2_Ready, Player2_Target, Player2_Run, Player2_Score,
	Compare, Winner);
SIGNAL State : StateType := Start;

CONSTANT StartNumber : unsigned(3 downto 0) := to_unsigned(0, 4); --both players start the loop here
CONSTANT Blank : std_logic_vector(41 downto 0) := (OTHERS => '1');

--buttons
SIGNAL StartClean, StartPrev, StartPress : std_logic := '0';
SIGNAL StopClean, StopPrev, StopPress : std_logic := '0';
SIGNAL SoftClean, SoftPrev, SoftPress : std_logic := '0';
SIGNAL HardReset : std_logic := '0';

--speed
SIGNAL SpeedReg : std_logic_vector(2 downto 0) := "001";
SIGNAL SpeedValid : std_logic;
SIGNAL SpeedTick, EzTick : std_logic;
SIGNAL SpeedHex : std_logic_vector(41 downto 0);
SIGNAL Flash : std_logic := '1';

--game
SIGNAL SeqLoad, SeqEnable : std_logic;
SIGNAL SeqNumber : unsigned(3 downto 0);
SIGNAL SeqVector : std_logic_vector(3 downto 0);
SIGNAL P1Enable, P2Enable, ResultClear : std_logic;
SIGNAL P1Clear, P2Clear, P1Turn, P2Turn : std_logic;
SIGNAL P1Reg, P2Reg : std_logic_vector(3 downto 0);
SIGNAL P1Number, P2Number : unsigned(3 downto 0);
SIGNAL P1Score, P2Score : unsigned(3 downto 0);
SIGNAL Phase : unsigned(1 downto 0) := "00";
SIGNAL Target : unsigned(3 downto 0);
SIGNAL TargetLatch : std_logic;

--display
SIGNAL Message : string(1 to 6);
SIGNAL MessageHex : std_logic_vector(41 downto 0);
SIGNAL Digit0 : unsigned(3 downto 0);
SIGNAL Digit0Hex : std_logic_vector(6 downto 0);
SIGNAL Show0 : std_logic;
SIGNAL Digit2 : unsigned(3 downto 0);
SIGNAL Digit2Hex : std_logic_vector(6 downto 0);
SIGNAL Show2 : std_logic;

component selectSpeed is
	GENERIC ( EzN : INTEGER := 25;
				 MedN : INTEGER := 24;
				 HardN : INTEGER := 23 );
	Port ( SeletedSpeed : in  std_logic_vector( 2 downto 0 );
			 Clkin : in std_logic;
			 toHex : out std_logic_vector( 41 downto 0 );
			 Clkout : out std_logic );
END component;

component PreScale is
GENERIC (N : INTEGER := 1 );
PORT
	(
		Clkin : IN std_logic;
		Clkout : OUT std_logic
	);
END component;

component sequenceCounter is
PORT
	(
		unsignLoad : IN unsigned(3 downto 0);
		Load : IN std_logic;
		Enable : IN std_logic;
		Clkin : IN std_logic;
		unsignOut : OUT unsigned(3 downto 0)
	);
END component;

component resultReg is
GENERIC (N : INTEGER := 1 );
PORT
	(
		Load : IN std_logic_vector(N-1 downto 0);
		Clear : IN std_logic;
		Enable : IN std_logic;
		Clkin : IN std_logic;
		RegOut : OUT std_logic_vector(N-1 downto 0)
	);
END component;

component scoreCompare is
	Port ( ChoosenNumber, PausedAtNumber : in  unsigned( 3 downto 0 );
			 Score : out unsigned( 3 downto 0 ) );
END component;

component wordtoHex is
	Port ( mustBe6Char : in  string( 1 to 6 );
			  WordOut : out std_logic_vector( 41 downto 0 ) );
END component;

component unsignToHex is
	Port ( D : in  unsigned( 3 downto 0 );
			 Y : out std_logic_vector( 6 downto 0 ) );
END component;

component targetGenerator is
	Port (Clkin : IN std_logic;  
         Clear : IN std_logic;   
         Latch : IN std_logic;   
         Target : OUT unsigned(3 downto 0) );
END component;

component debounce is
GENERIC (N : INTEGER := 20 );
PORT
	(
		Clkin : IN std_logic;
		ButtonIn : IN std_logic;
		Clean : OUT std_logic
	);
END component;

BEGIN

SS0 : selectSpeed generic map ( EzN => EzN, MedN => MedN, HardN => HardN ) port map ( SeletedSpeed => SpeedReg, Clkin => Clkin, toHex => SpeedHex, Clkout => SpeedTick );
PS0 : PreScale generic map ( N => EzN ) port map ( Clkin => Clkin, Clkout => EzTick );
SC0 : sequenceCounter port map ( unsignLoad => StartNumber, Load => SeqLoad, Enable => SeqEnable, Clkin => Clkin, unsignOut => SeqNumber );
RR1 : resultReg generic map ( N => 4 ) port map ( Load => SeqVector, Clear => P1Clear, Enable => P1Enable, Clkin => Clkin, RegOut => P1Reg );
RR2 : resultReg generic map ( N => 4 ) port map ( Load => SeqVector, Clear => P2Clear, Enable => P2Enable, Clkin => Clkin, RegOut => P2Reg );
SR1 : scoreCompare port map ( ChoosenNumber => Target, PausedAtNumber => P1Number, Score => P1Score );
SR2 : scoreCompare port map ( ChoosenNumber => Target, PausedAtNumber => P2Number, Score => P2Score );
WTH : wordtoHex port map ( mustBe6Char => Message, WordOut => MessageHex );
UH0 : unsignToHex port map ( D => Digit0, Y => Digit0Hex );
UH2 : unsignToHex port map ( D => Digit2, Y => Digit2Hex );
TG0 : targetGenerator port map ( Clkin => Clkin, Clear => HardReset, Latch => TargetLatch, Target => Target );
DB0 : debounce generic map ( N => DebounceN ) port map ( Clkin => Clkin, ButtonIn => KEY(0), Clean => StopClean );
DB1 : debounce generic map ( N => DebounceN ) port map ( Clkin => Clkin, ButtonIn => KEY(1), Clean => StartClean );
DB2 : debounce generic map ( N => DebounceN ) port map ( Clkin => Clkin, ButtonIn => KEY(2), Clean => SoftClean );
DB3 : debounce generic map ( N => DebounceN ) port map ( Clkin => Clkin, ButtonIn => KEY(3), Clean => HardReset );

SeqVector <= std_logic_vector(SeqNumber);
P1Number <= unsigned(P1Reg);
P2Number <= unsigned(P2Reg);

-- Buttons: 1 flip flop to sync, then 1 more to find the press (one pulse per press)
PROCESS (Clkin)
BEGIN
IF rising_edge(Clkin) THEN
StartPrev <= StartClean;
StopPrev <= StopClean;
SoftPrev <= SoftClean;
END IF;
END PROCESS;

StartPress <= StartClean AND NOT StartPrev;
StopPress <= StopClean AND NOT StopPrev;
SoftPress <= SoftClean AND NOT SoftPrev;

SpeedValid <= '1' WHEN SW = "001" OR SW = "010" OR SW = "100" ELSE '0';

-- Game Loop
PROCESS (Clkin)
BEGIN
IF rising_edge(Clkin) THEN
IF HardReset = '1' THEN
State <= Start;
Phase <= "00";
SpeedReg <= "001";
Flash <= '1';
ELSE

IF SpeedTick = '1' THEN
Flash <= NOT Flash;
END IF;

IF State = SetupFlashing THEN
SpeedReg <= SW;
END IF;

IF SoftPress = '1' AND P1Turn = '1' THEN
State <= Player1_Ready;
ELSIF SoftPress = '1' AND P2Turn = '1' THEN
State <= Player2_Ready;
ELSE
CASE State IS
	WHEN Start =>
					IF StartPress = '1' THEN State <= SetupFlashing; END IF;
	WHEN SetupFlashing =>
					IF StartPress = '1' AND SpeedValid = '1' THEN State <= SetupConfirm; END IF;
	WHEN SetupConfirm =>
					IF StartPress = '1' THEN State <= Player1_Ready; END IF;
	WHEN Player1_Ready =>
					IF StartPress = '1' THEN State <= Player1_Target; END IF;
	WHEN Player1_Target =>
					IF StartPress = '1' THEN State <= Player1_Run; END IF;
	WHEN Player1_Run =>
					IF StopPress = '1' THEN State <= Player1_Score; END IF;
	WHEN Player1_Score =>
					IF StartPress = '1' THEN State <= Player2_Ready; END IF;
	WHEN Player2_Ready =>
					IF StartPress = '1' THEN State <= Player2_Target; END IF;
	WHEN Player2_Target =>
					IF StartPress = '1' THEN State <= Player2_Run; END IF;
	WHEN Player2_Run =>
					IF StopPress = '1' THEN State <= Player2_Score; END IF;
	WHEN Player2_Score =>
					IF StartPress = '1' THEN State <= Compare; Phase <= "00"; END IF;
	WHEN Compare =>
					IF StartPress = '1' THEN State <= Winner;
					ELSIF EzTick = '1' THEN Phase <= Phase + 1; --P1 score, blank, P2 score, blank, repeat
					END IF;
	WHEN Winner =>
					IF StartPress = '1' THEN State <= Start; END IF;
	WHEN others =>
					State <= Start;
END CASE;
END IF;

END IF;
END IF;
END PROCESS;

-- Each State Controls:
SeqLoad <= '1' WHEN State = Player1_Ready OR State = Player1_Target OR State = Player2_Ready OR State = Player2_Target ELSE '0';
SeqEnable <= SpeedTick WHEN (State = Player1_Run OR State = Player2_Run) AND StopPress = '0' ELSE '0';
P1Enable <= StopPress WHEN State = Player1_Run ELSE '0';
P2Enable <= StopPress WHEN State = Player2_Run ELSE '0';
ResultClear <= '1' WHEN State = Start OR HardReset = '1' ELSE '0';
TargetLatch <= StartPress WHEN State = SetupConfirm ELSE '0';
P1Turn <= '1' WHEN State = Player1_Ready OR State = Player1_Target OR State = Player1_Run OR State = Player1_Score ELSE '0';
P2Turn <= '1' WHEN State = Player2_Ready OR State = Player2_Target OR State = Player2_Run OR State = Player2_Score ELSE '0';
P1Clear <= '1' WHEN ResultClear = '1' OR (SoftPress = '1' AND P1Turn = '1') ELSE '0';
P2Clear <= '1' WHEN ResultClear = '1' OR (SoftPress = '1' AND P2Turn = '1') ELSE '0';

-- Each State Shows:
PROCESS (State, Phase, SeqNumber, P1Score, P2Score, Target)
BEGIN
Message <= "      ";
Digit0 <= SeqNumber;
Show0 <= '0';
Digit2 <= Target;
Show2 <= '0';
	CASE State IS
		WHEN Start =>
						Message <= "StArt ";
		WHEN SetupFlashing =>
						Message <= "StArt "; --shown when the speed switches are not Ez/Med/Hard
		WHEN Player1_Ready =>
						Message <= "P1    ";
		WHEN Player1_Target =>
						Message <= "P1    "; Show2 <= '1';
		WHEN Player1_Run =>
						Message <= "P1    "; Show2 <= '1'; Show0 <= '1';
		WHEN Player1_Score =>
						Message <= "P1    "; Digit0 <= P1Score; Show0 <= '1';
		WHEN Player2_Ready =>
						Message <= "P2    ";
		WHEN Player2_Target =>
						Message <= "P2    "; Show2 <= '1';
		WHEN Player2_Run =>
						Message <= "P2    "; Show2 <= '1'; Show0 <= '1';
		WHEN Player2_Score =>
						Message <= "P2    "; Digit0 <= P2Score; Show0 <= '1';
		WHEN Compare =>
						IF Phase = "00" THEN Message <= "P1    "; Digit0 <= P1Score; Show0 <= '1';
						ELSIF Phase = "10" THEN Message <= "P2    "; Digit0 <= P2Score; Show0 <= '1';
						END IF;
		WHEN Winner =>
						IF P1Score < P2Score THEN Message <= "P1    ";
						ELSIF P2Score < P1Score THEN Message <= "P2    ";
						ELSE Message <= "tIE   ";
						END IF;
		WHEN others =>
						NULL;
	END CASE;
END PROCESS;

PROCESS (State, Flash, SpeedValid, SpeedHex, MessageHex, Show0, Digit0Hex, Show2, Digit2Hex)
BEGIN
	IF State = SetupFlashing THEN
		IF Flash = '0' THEN HexOut <= Blank;
		ELSIF SpeedValid = '1' THEN HexOut <= SpeedHex;
		ELSE HexOut <= MessageHex;
		END IF;
	ELSIF State = SetupConfirm THEN
		HexOut <= SpeedHex;
	ELSE
		HexOut <= MessageHex;
		IF Show0 = '1' THEN HexOut(6 downto 0) <= Digit0Hex; END IF;
		IF Show2 = '1' THEN HexOut(20 downto 14) <= Digit2Hex; END IF;
	END IF;
END PROCESS;

LEDR(2 downto 0) <= SpeedReg;
LEDR(6 downto 3) <= "0000";
LEDR(7) <= '1' WHEN State = SetupFlashing AND SpeedValid = '0' ELSE '0'; 
LEDR(8) <= '1' WHEN P1Turn = '1' OR State = Start OR State = SetupFlashing OR State = SetupConfirm ELSE '0'; --player 1
LEDR(9) <= P2Turn; --player 2

END Behavior;
