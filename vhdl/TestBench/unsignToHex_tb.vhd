LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY unsignToHex_tb IS 
END unsignToHex_tb; 

ARCHITECTURE Sim OF unsignToHex_tb IS

component unsignToHex IS 
Port ( D : in  unsigned( 3 downto 0 );
			 Y : out std_logic_vector( 6 downto 0 ) );
END component; 

SIGNAL D : unsigned(3 downto 0) := (others => '0');
SIGNAL Y : std_logic_vector(6 downto 0);

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : unsignToHex port map ( D => D, Y => Y ); 

CLK : PROCESS

END Sim;
