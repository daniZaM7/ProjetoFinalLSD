library ieee;
use IEEE.STD_LOGIC_1164.all;
use ieee.numeric_std.all;

entity ControlTemperature is
    port (
        clk       : in std_logic;
        enable    : in std_logic;
        reset     : in std_logic;
        heat_on   : in std_logic; 
        temperatura_media : in std_logic_vector(9 downto 0); -- TEMPERATURA MEDIA -- vem do register
        new_temperatura_media   : out std_logic_vector(9 downto 0) -- NOVA TEMPERATURA MEDIA 
    );
end entity;

architecture Behavioral of ControlTemperature is
    signal average_temp : integer; 
    signal actual_temp : integer := 20;

begin
	 average_temp <= to_integer(unsigned(temperatura_media));
    process(clk, reset)
    begin
        if reset = '1' then
            actual_temp <= 20;
        elsif rising_edge(clk) then
            if enable = '1' then
                if heat_on = '1' then
                    if average_temp >= actual_temp then
                        actual_temp <= actual_temp + 10;
                    elsif average_temp < actual_temp then
                        actual_temp <= actual_temp - 5;
                    end if;
                else
						  actual_temp <= actual_temp - 5;
                    if (actual_temp) <= 25 then
                        actual_temp <= 20;
                    end if;
                end if;
            end if;
        end if;
    end process;

    new_temperatura_media <= std_logic_vector(to_unsigned(actual_temp, 10)); 
end architecture;
