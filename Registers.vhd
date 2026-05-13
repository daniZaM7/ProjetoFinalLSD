library ieee;
use IEEE.STD_LOGIC_1164.all;
use ieee.numeric_std.all;

entity Registers is
	port(
		Clk		: in std_logic;
		
		enable	: in std_logic;
		enable1  : in std_logic; --para o relogio
		
		reset		: in std_logic;
		increment : in std_logic; -- KEY1
		decrement : in std_logic; -- KEY2
		-- KEY0 = '0'  passa para modo manual
		-- KEY3 alarm off
		
--		-- SW0
		
		entrada : std_logic_vector(1 downto 0);
		
		temperatura_media : out std_logic_vector(9 downto 0); --TEMPERATURA MEDIA
		
		hours_tempo_assadura 	: out std_logic_vector(5 downto 0); -- TEMPO ASSADURA
		minutes_tempo_assadura	: out std_logic_vector(5 downto 0); -- TEMPO ASSADURA
		
		hours_hora_terminal 	: out std_logic_vector(5 downto 0); -- HORA TERMINAL
		minutes_hora_terminal	: out std_logic_vector(5 downto 0);	-- HORA TERMINAL
		
		hours_relogio 	: out std_logic_vector(5 downto 0); -- RELOGIO
		minutes_relogio	: out std_logic_vector(5 downto 0);	-- RELOGIO
		
		reset_registers_variables : in std_logic   -----------------------------------------------------------------------
		
		);
end entity;

architecture Behavioral of Registers is
	
	signal temperatura_media_count: unsigned(9 downto 0); --TEMPERATURA MEDIA
	
	signal min_count  : integer := 0; -- TEMPO ASSADURA
   signal hour_count : integer := 0; -- TEMPO ASSADURA
	
	signal min_count1  : integer := 0; -- HORA TERMINAL
   signal hour_count1 : integer := 0; -- HORA TERMINAL
	
	signal min_count2  : integer := 0; -- RELOGIO
   signal hour_count2 : integer := 0; -- RELOGIO
begin
	process(Clk,reset)
	begin
		if (rising_edge(Clk) and enable='1' and entrada="00") then --TEMPERATURA MEDIA
			if (reset = '1' or reset_registers_variables = '1') then
				temperatura_media_count <= ("0000000000"); -- ver se a temperatura ao inicio meto integer ou continua binario -----
			elsif (increment = '1') then
				temperatura_media_count <= temperatura_media_count + 5;
				if (temperatura_media_count = "0100101100") then -- TER EM ATENCAO SE ISTO ESTA CORRETO NA HORA DE FAZER A DEMO -------------------
					temperatura_media_count <= (others => '0');
				end if;
			elsif (decrement='1') then
				temperatura_media_count <= temperatura_media_count - 5;
				if (temperatura_media_count = ("0000000000")) then
					temperatura_media_count <= "0100101100";
				end if;
			end if;
		end if; -----------------------------------------------------------------------
		
		if (rising_edge(Clk) and enable='1' and entrada="01") then --TEMPO ASSADURA
			if (reset = '1' or reset_registers_variables = '1') then
				min_count <= 0;
            hour_count <= 0;
			elsif rising_edge(Clk) then
            if enable = '1' then
                if (increment = '1') then
                    if min_count = 59 then
                        min_count <= 0;
                        if hour_count = 23 then
                            hour_count <= 0;
                        else
                            hour_count <= hour_count + 1;
                        end if;
                    else
                        min_count <= min_count + 1;
                    end if;
                elsif (decrement = '1') then
                    if min_count = 0 then
                        min_count <= 59;
                        if hour_count /= 0 then
                            hour_count <= hour_count - 1;
                        else
                            hour_count <= 23;
                        end if;
                    else
                        min_count <= min_count - 1;
                    end if;
                end if;
            end if;
        end if;
		end if; -----------------------------------------------------------------------
		
		if (rising_edge(Clk) and enable='1' and entrada="10") then --HORA TERMINAL
			if (reset = '1' or reset_registers_variables = '1') then
				min_count1 <= 0;
            hour_count1 <= 0;
			elsif rising_edge(Clk) then
            if enable = '1' then
                if (increment = '1') then
                    if min_count1 = 59 then
                        min_count1 <= 0;
                        if hour_count1 = 23 then
                            hour_count1 <= 0;
                        else
                            hour_count1 <= hour_count1 + 1;
                        end if;
                    else
                        min_count1 <= min_count1 + 1;
                    end if;
                elsif (decrement = '1') then
                    if min_count1 = 0 then
                        min_count1 <= 59;
                        if hour_count1 /= 0 then
                            hour_count1 <= hour_count1 - 1;
                        else
                            hour_count1 <= 23;
                        end if;
                    else
                        min_count1 <= min_count1 - 1;
                    end if;
                end if;
            end if;
        end if;
		end if; -----------------------------------------------------------------
		
		if rising_edge(clk) and enable1 = '1' and entrada = "11" then
            if reset = '1' then
                min_count2 <= 0;
                hour_count2 <= 0;
            elsif enable1 = '1' then
                if min_count2 = 59 then
                    min_count2 <= 0;
                    if hour_count2 = 23 then
                        hour_count2 <= 0;
                    else
                        hour_count2 <= hour_count2 + 1;
                    end if;
                else
                    min_count2 <= min_count2 + 1;
                end if;
            end if;

            if increment = '1' and enable = '1' then
                if min_count2 = 59 then
                    min_count2 <= 0;
                    if hour_count2 = 23 then
                        hour_count2 <= 0;
                    else
                        hour_count2 <= hour_count2 + 1;
                    end if;
                else
                    min_count2 <= min_count2 + 1;
                end if;
            end if;

            if decrement = '1' and enable = '1' then
                if min_count2 = 0 then
                    min_count2 <= 59;
                    if hour_count2 = 0 then
                        hour_count2 <= 23;
                    else
                        hour_count2 <= hour_count2 - 1;
                    end if;
                else
                    min_count2 <= min_count2 - 1;
                end if;
            end if;
        end if; ---------------------------------------------------------------------------
end process;
	temperatura_media <= std_logic_vector(temperatura_media_count); -- TEMPERATURA MEDIA
	
	hours_tempo_assadura <= std_logic_vector(to_unsigned(hour_count, 6)); --TEMPO ASSADURA
   minutes_tempo_assadura <= std_logic_vector(to_unsigned(min_count, 6)); --TEMPO ASSADURA
	
	hours_hora_terminal <= std_logic_vector(to_unsigned(hour_count1, 6)); --HORA TERMINAL
   minutes_hora_terminal <= std_logic_vector(to_unsigned(min_count1, 6)); --HORA TERMINAL
	
	hours_relogio <= std_logic_vector(to_unsigned(hour_count2, 6)); --RELOGIO
   minutes_relogio <= std_logic_vector(to_unsigned(min_count2, 6)); --RELOGIO
	 
end architecture;
		