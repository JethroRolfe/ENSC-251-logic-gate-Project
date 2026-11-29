LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY scoreCompare_tb IS 
END scoreCompare_tb; 

ARCHITECTURE Sim OF scoreCompare_tb IS

component scoreCompare IS 
Port ( ChoosenNumber, PausedAtNumber : in  unsigned( 3 downto 0 );
			 Score : out unsigned( 3 downto 0 ) );
END component; 

SIGNAL 

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : scoreCompare port map ( ChoosenNumber => ChoosenNumber, PausedAtNumber => PausedAtNumber, Score => Score ); 

CLK : PROCESS

END Sim;
