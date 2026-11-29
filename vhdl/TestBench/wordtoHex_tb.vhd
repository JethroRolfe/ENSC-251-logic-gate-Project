LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY wordtoHex_tb IS 
END wordtoHex_tb; 

ARCHITECTURE Sim OF wordtoHex_tb IS

component wordtoHex IS 
Port ( mustBe6Char : in  string( 1 to 6 );
		 WordOut : out std_logic_vector( 41 downto 0 ) );
END component; 

SIGNAL 

CONSTANT MaxWait : INTEGER := 20; --worst case 
BEGIN 

DUT : wordtoHex port map ( mustBe6Char => mustBe6Char, WordOut => WordOut ); 

CLK : PROCESS

END Sim;
