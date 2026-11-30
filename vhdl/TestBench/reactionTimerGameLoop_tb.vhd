LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY reactionTimerGameLoop_tb IS
END reactionTimerGameLoop_tb;

ARCHITECTURE Sim OF reactionTimerGameLiip_tb IS 

component reactionTimerGameLoop IS 
  GENERIC ( 
    EzN : INTEGER := 25;
    MedN : INTEGER := 24;
    HardN : INTEGER := 23;
    DebounceN : INTEGER := 20
  );

  PORT ( 
    Clkin : IN std_logic;
    KEY : IN std_logic_vector(3 downto 0);
    SW : IN std_logic_vector(2 downto 0);
    HexOut : OUT std_logic_vector(41 downto 0);
    LEDR : OUT std_logic_vector(9 downto 0)
);

END component;

SIGNAL Clkin : std_logic := '0';
SIGNAL KEY : std_logic_vector(3 downto 0) := "1111";
SIGNAL SW : std_logic_vector(2 downto 0) := "001";

SIGNAL HexOut : std_logic_vector(41 downto 0); 
SIGNAL LEDR : std_logic_vector(9 downto 0);

CONSTANT ClkPeriod : TIME := 20 ns; 

BEGIN 

DUT : reactionTimerGameLoop
  generic map ( 
    EzN => 6,
    MedN => 5, 
    HardN => 4, 
    DebounceN => 1
    ) 

port map (
  Clkin => Clkin,
  KEY => KEY,
  SW => SW, 
  HexOut => HexOut, 
  LEDR => LEDR
  );

  -- CLOCK 
  CLK : PROCESS 
  BEGIN 
    Clkin <= '0';
    wait for ClkPeriod/2; 

    Clkin <= '1'; 
    wait for ClkPeriod/2; 
END PROCESS;

-- Stimulus

      STIM : PROCESS 
        BEGIN 
  -- INITIAL STAtE 
          wait for ClkPeriod*20; 

          assert LEDR(8) = '1' 
          report "Player 1 indicator not active at start ip" 
          severity error;

        -- easy mode 
        SW <= "001"; 

KEY <= "1101"; 
wait for ClkPeriod*8;
KEY <= "1111"; 
wait for ClkPeriod*20;

-- confirm speed   
KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

  -- player 1 reader target 
  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

-- player 1 target run 
  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

  -- letting sequence run 
  wait for ClkPeriod*100; 

  -- stop player 1 
  KEY <= "1110"; 
wait for ClkPeriod*8; 
  KEY <="1111"; 
wait for ClkPeriod*40; 

  -- Player 2 ready

  KEY <= "1101"; 
wait for ClkPeriod*8;
  KEY <= "1111"; 
wait for ClkPeriod*20;

  --Player 2 target 

  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

  -- player 2 run 
  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

  -- run player 2 
  wait for ClkPeriod*70; 

  -- stop player 2
  KEY <= "1110"; 
wait for ClkPeriod*8; 
  KEY <= "1111" ;
wait for ClkPeriod*40;

  -- Compare State 
  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*80;

  -- Winner state

  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*80;

  -- Hard reset
  KEY <= "0111";           -- KEY3 pressed
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

assert LEDR(8) = '1'
report "Hard reset failed"
severity error;

--medium speed chceck 
  SW <= "010";

KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

  -- hard reset 

  KEY <= "0111";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

  -- hard speed 
  SW <= "100";

KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

-- soft reset 

  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

-- Soft Reset (KEY2)

KEY <= "1011";
wait for ClkPeriod*8;LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY reactionTimerGameLoop_tb IS
END reactionTimerGameLoop_tb;

ARCHITECTURE Sim OF reactionTimerGameLiip_tb IS 

component reactionTimerGameLoop IS 
  GENERIC ( 
    EzN : INTEGER := 25;
    MedN : INTEGER := 24;
    HardN : INTEGER := 23;
    DebounceN : INTEGER := 20
  );

  PORT ( 
    Clkin : IN std_logic;
    KEY : IN std_logic_vector(3 downto 0);
    SW : IN std_logic_vector(2 downto 0);
    HexOut : OUT std_logic_vector(41 downto 0);
    LEDR : OUT std_logic_vector(9 downto 0)
);

END component;

SIGNAL Clkin : std_logic := '0';
SIGNAL KEY : std_logic_vector(3 downto 0) := "1111";
SIGNAL SW : std_logic_vector(2 downto 0) := "001";

SIGNAL HexOut : std_logic_vector(41 downto 0); 
SIGNAL LEDR : std_logic_vector(9 downto 0);

Constant ClkPeriod : TIME := 20ns; 

BEGIN 

DUT : reactionTimerGameLoop
  generic map ( 
    EzN => 6,
    MedN => 5, 
    HardN => 4, 
    DebounceN => 1
    ) 

port map (
  Clkin => Clkin,
  KEY => KEY,
  SW => SW, 
  HexOut => HexOut, 
  LEDR => LEDR
  );

  -- CLOCK 
  CLK : PROCESS 
  BEGIN 
    Clkin <= '0';
    wait for ClkPeriod/2; 

    Clkin <= '1'; 
    wait for ClkPeriod/2; 
END PROCESS;

-- Stimulus

      STIM : PROCESS 
        BEGIN 
  -- INITIAL STAtE 
          wait for ClkPeriod*20; 

          assert LEDR(8) = '1' 
          report "Player 1 indicator not active at start ip" 
          severity error;

        -- easy mode 
        SW <= "001"; 

KEY <= "1101"; 
wait for ClkPeriod*8;
KEY <= "1111"; 
wait for ClkPeriod*20;
  assert LEDR(2 downto 0) = "001"
report "Easy speed selection failed"
severity error;

-- confirm speed   
KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

  -- player 1 reader target 
  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

-- player 1 target run 
  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;
  assert LEDR(8) = '1'
report "Player1 indicator not active"
severity error;

  -- letting sequence run 
  wait for ClkPeriod*100; 

    assert HexOut(6 downto 0) /= "1111111"
report "Sequence digit not displayed during Player1 run"
severity error;

  -- stop player 1 
  KEY <= "1110"; 
wait for ClkPeriod*8; 
  KEY <="1111"; 
wait for ClkPeriod*40; 

  -- Player 2 ready

  KEY <= "1101"; 
wait for ClkPeriod*8;
  KEY <= "1111"; 
wait for ClkPeriod*20;

  --Player 2 target 

  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

  assert LEDR(9) = '1'
report "Player2 indicator not active"
severity error;

  -- player 2 run 
  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

  -- run player 2 
  wait for ClkPeriod*70; 

  -- stop player 2
  KEY <= "1110"; 
wait for ClkPeriod*8; 
  KEY <= "1111" ;
wait for ClkPeriod*40;

  -- Compare State 
  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*80;

  assert LEDR(8) = '0' and LEDR(9) = '0'
report "Compare state indicators incorrect"
severity error;

  -- Winner state

  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*80;

  -- Hard reset
  KEY <= "0111";           -- KEY3 pressed
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

assert LEDR(8) = '1'
report "Hard reset failed"
severity error;

--medium speed chceck 
  SW <= "010";

KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

  assert LEDR(2 downto 0) = "010"
report "Medium speed selection failed"
severity error;
  -- hard reset 

  KEY <= "0111";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

  -- hard speed 
  SW <= "100";

KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

  assert LEDR(2 downto 0) = "100"
report "Hard speed selection failed"
severity error;

-- soft reset 

  KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*20;

KEY <= "1101";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

  assert LEDR(8) = '1'
report "Soft reset failed to return to Player1"
severity error;

-- Soft Reset (KEY2)

KEY <= "1011";
wait for ClkPeriod*8;
KEY <= "1111";
wait for ClkPeriod*40;

  -- end 
  report "reactionTimerGameLoop_tb passed"; 

wait for 100 ns;

  assert false
  report "simulation finished" 
  severity failure;

END PROCESS;

END SIM; 
KEY <= "1111";
wait for ClkPeriod*40;

  -- end 
  report "reactionTimerGameLoop_tb passed"; 

wait for 100 ns;

  assert false
  report "simulation finished" 
  severity failure;

END PROCESS; 

END Sim;
