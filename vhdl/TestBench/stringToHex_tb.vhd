LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY stringToHex_tb IS 
END stringToHex_tb; 

ARCHITECTURE Sim OF stringToHex_tb IS

component stringToHex IS 
Port ( char : in  string( 1 to 1 );
			 Y : out std_logic_vector( 6 downto 0 ) );
END component; 

SIGNAL char : string(1 to 1);
SIGNAL Y : std_logic_vector(6 downto 0);

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : stringToHex port map ( char => char, Y => Y ); 

CLK : PROCESS

END Sim;
