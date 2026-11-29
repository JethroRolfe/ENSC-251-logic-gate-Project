LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY segDecoder_tb IS 
END segDecoder_tb; 

ARCHITECTURE Sim OF segDecoder_tb IS

component segDecoder IS 
Port ( D : in  unsigned( 3 downto 0 );
			 Y : out std_logic_vector( 6 downto 0 ) );
END component; 

SIGNAL 

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : segDecoder port map ( D => D, Y => Y ); 

CLK : PROCESS

END Sim;
