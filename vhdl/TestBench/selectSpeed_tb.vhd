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

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : selectSpeed port map ( SeletedSpeed => SeletedSpeed, Clkin => Clkin, toHex => toHex, Clkout => Clkout ); 

CLK : PROCESS

END Sim;
