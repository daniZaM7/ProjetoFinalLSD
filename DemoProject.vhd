library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DemoProject is
    port (
        CLOCK_50 : in STD_LOGIC;
        SW : in std_logic_vector(17 downto 0);
        KEY : in std_logic_vector(3 downto 0);
        LEDR : out std_logic_vector(3 downto 0);
        HEX0 : out STD_LOGIC_VECTOR(6 downto 0);
        HEX1 : out STD_LOGIC_VECTOR(6 downto 0);
        HEX2 : out STD_LOGIC_VECTOR(6 downto 0);
        HEX3 : out STD_LOGIC_VECTOR(6 downto 0);
        HEX4 : out STD_LOGIC_VECTOR(6 downto 0);
        HEX5 : out STD_LOGIC_VECTOR(6 downto 0);
        HEX6 : out STD_LOGIC_VECTOR(6 downto 0);
        HEX7 : out STD_LOGIC_VECTOR(6 downto 0)
    );
end DemoProject;

architecture Structural of DemoProject is
    signal s_Clk1Hz    : std_logic;
    signal sync_sw : std_logic_vector(17 downto 0);
	 
    signal s_KEY1 : std_logic;
    signal s_KEY2 : std_logic;
	 signal s_KEY3 : std_logic;
	 
    signal s_entrada : std_logic_vector(1 downto 0);
	 
    signal s_temperatura_media : std_logic_vector(9 downto 0);
	 
    signal s_hours_tempo_assadura : std_logic_vector(5 downto 0);
    signal s_minutes_tempo_assadura : std_logic_vector(5 downto 0);
	 
    signal s_hours_hora_terminal : std_logic_vector(5 downto 0);
    signal s_minutes_hora_terminal : std_logic_vector(5 downto 0);
	 
    signal s_hours_relogio : std_logic_vector(5 downto 0);
    signal s_minutes_relogio : std_logic_vector(5 downto 0);
	 
    signal min_units : std_logic_vector(3 downto 0);
    signal min_tens : std_logic_vector(3 downto 0);
    signal hour_units : std_logic_vector(3 downto 0);
    signal hour_tens : std_logic_vector(3 downto 0);
	 
	 signal min_units_hex0 : std_logic_vector(3 downto 0);
    signal min_tens_hex0 : std_logic_vector(3 downto 0);
    signal hour_units_hex0 : std_logic_vector(3 downto 0);
    signal hour_tens_hex0 : std_logic_vector(3 downto 0);
	 
	 signal s_heat_on : std_logic;
	 
	 signal s_new_temperatura_media : std_logic_vector(9 downto 0);
	 
	 signal s_blinkLeds_1hz : std_logic;
	 signal s_blinkLeds_1hz_4Bits : std_logic_vector(3 downto 0);
	 
	 signal s_enable_blink_4bits : std_logic_vector(3 downto 0);
	 signal s_enable_blink : std_logic;
	 
	 signal s_reset_registers_variables : std_logic;
	 

begin
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            sync_sw <= SW; -- Usar depois o SW como sync_sw()
        end if;
    end process;
	 
    pulse_1hz: entity work.PulseGenerator(Behavioral)
        generic map(MAX => 50_000_000)
        port map(
            clk   => CLOCK_50,
            reset => '0',
            pulse => s_Clk1Hz
        );
	  blinkForLeds_1hz : work.BlinkGenerator(Behavioral)
		  generic map(NUMBER_STEPS => 50_000_000)
		  port map(clk   => CLOCK_50,
					 reset  => '0',
					 blink  => s_blinkLeds_1hz
	);
	
	s_blinkLeds_1hz_4Bits <= (others => s_blinkLeds_1hz);
	 
    debouncerKey1 : entity work.DebounceUnit(Behavioral)
        generic map(
            kHzClkFreq => 50000,
            mSecMinInWidth => 100,
            inPolarity => '0',
            outPolarity => '1'
        )
        port map(
            refClk => CLOCK_50,
            dirtyIn => KEY(1),
            pulsedOut => s_KEY1
        );

    debouncerKey2 : entity work.DebounceUnit(Behavioral)
        generic map(
            kHzClkFreq => 50000,
            mSecMinInWidth => 100,
            inPolarity => '0',
            outPolarity => '1'
        )
        port map(
            refClk => CLOCK_50,
            dirtyIn => KEY(2),
            pulsedOut => s_KEY2
        );
		  
	 debouncerKey3 : entity work.DebounceUnit(Behavioral)
        generic map(
            kHzClkFreq => 50000,
            mSecMinInWidth => 100,
            inPolarity => '0',
            outPolarity => '1'
        )
        port map(
            refClk => CLOCK_50,
            dirtyIn => KEY(3),
            pulsedOut => s_KEY3
        );
		  
    registers : entity work.Registers(Behavioral)
        port map(
            Clk => CLOCK_50,
				
            enable => '1',
            enable1 => s_Clk1Hz,
				
            reset => sync_sw(0),
				
            increment => s_KEY1,
            decrement => s_KEY2,
				
            entrada => s_entrada,
				
            temperatura_media => s_temperatura_media,
				
            hours_tempo_assadura => s_hours_tempo_assadura,
            minutes_tempo_assadura => s_minutes_tempo_assadura,
				
            hours_hora_terminal => s_hours_hora_terminal,
            minutes_hora_terminal => s_minutes_hora_terminal,
				
            hours_relogio => s_hours_relogio,
            minutes_relogio => s_minutes_relogio,
				
				reset_registers_variables => s_reset_registers_variables
        );
	 s_entrada <= sync_sw(2 downto 1);
	 
	  temperature : entity work.ControlTemperature(Behavioral)
			port map(
					clk      => CLOCK_50,
					enable    => s_Clk1Hz,
					reset     => sync_sw(0),
					heat_on    => s_heat_on,
					temperatura_media => s_temperatura_media,
					new_temperatura_media   =>  s_new_temperatura_media -------------------------------------------------------
				);
	
		fsm : entity work.FornoFSM(Behavioral)
			port map(
					clk => CLOCK_50,
					reset => sync_sw(0),
					
					hours_tempo_assadura => s_hours_tempo_assadura,
					minutes_tempo_assadura => s_minutes_tempo_assadura,
				
					hours_hora_terminal => s_hours_hora_terminal,
					minutes_hora_terminal => s_minutes_hora_terminal,
				
					hours_relogio => s_hours_relogio,
					minutes_relogio => s_minutes_relogio,
					
					button => s_KEY3,
					heat_on => s_heat_on,
					notify_user => s_enable_blink,
					
     				reset_registers_variables => s_reset_registers_variables -----------------------------------------
					
					--actual_state => --LED-----------------------------------------------------------------------------------
					);
					
	 s_enable_blink_4bits <= (others => s_enable_blink);
	 LEDR(3 downto 0) <= s_blinkLeds_1hz_4Bits and s_enable_blink_4bits;
					
    process(s_entrada)
    begin
        case s_entrada is
            when "11" =>
                -- Relogio mode
                min_units <= std_logic_vector(to_unsigned(to_integer(unsigned(s_minutes_relogio)) mod 10, 4));
                min_tens <= std_logic_vector(to_unsigned(to_integer(unsigned(s_minutes_relogio)) / 10, 4));
                hour_units <= std_logic_vector(to_unsigned(to_integer(unsigned(s_hours_relogio)) mod 10, 4));
                hour_tens <= std_logic_vector(to_unsigned(to_integer(unsigned(s_hours_relogio)) / 10, 4));
            when "10" =>
                -- Hora Terminal mode
                min_units <= std_logic_vector(to_unsigned(to_integer(unsigned(s_minutes_hora_terminal)) mod 10, 4));
                min_tens <= std_logic_vector(to_unsigned(to_integer(unsigned(s_minutes_hora_terminal)) / 10, 4));
                hour_units <= std_logic_vector(to_unsigned(to_integer(unsigned(s_hours_hora_terminal)) mod 10, 4));
                hour_tens <= std_logic_vector(to_unsigned(to_integer(unsigned(s_hours_hora_terminal)) / 10, 4));
            when "01" =>
                -- Tempo Assadura mode
                min_units <= std_logic_vector(to_unsigned(to_integer(unsigned(s_minutes_tempo_assadura)) mod 10, 4));
                min_tens <= std_logic_vector(to_unsigned(to_integer(unsigned(s_minutes_tempo_assadura)) / 10, 4));
                hour_units <= std_logic_vector(to_unsigned(to_integer(unsigned(s_hours_tempo_assadura)) mod 10, 4));
                hour_tens <= std_logic_vector(to_unsigned(to_integer(unsigned(s_hours_tempo_assadura)) / 10, 4));
            when "00" =>
                -- Temperatura media
                min_units_hex0 <= std_logic_vector(to_unsigned(to_integer(unsigned(s_temperatura_media)) rem 10, 4));
                min_tens_hex0 <= std_logic_vector(to_unsigned(to_integer(unsigned(s_temperatura_media) / 10) rem 10, 4));
                hour_units_hex0 <= std_logic_vector(to_unsigned(to_integer(unsigned(s_temperatura_media) / 100), 4));
                hour_tens_hex0 <= (others => '0');
					 
					 --Nova temperatura
					 min_units <= std_logic_vector(to_unsigned(to_integer(unsigned(s_new_temperatura_media)) rem 10, 4));
                min_tens <= std_logic_vector(to_unsigned(to_integer(unsigned(s_new_temperatura_media) / 10) rem 10, 4));
                hour_units <= std_logic_vector(to_unsigned(to_integer(unsigned(s_new_temperatura_media) / 100), 4));
                hour_tens <= (others => '0');
					 
					 
        end case;
    end process;

    -- Instantiate the SevenSegmentDisplayer for each display
    seg0: entity work.SevenSegmentDisplayer
        port map(bcd => min_units_hex0, seg_out => HEX0);
    seg1: entity work.SevenSegmentDisplayer
        port map(bcd => min_tens_hex0, seg_out => HEX1);
    seg2: entity work.SevenSegmentDisplayer
        port map(bcd => hour_units_hex0, seg_out => HEX2);
    seg3: entity work.SevenSegmentDisplayer
        port map(bcd => hour_tens_hex0, seg_out => HEX3);
		  
    seg4: entity work.SevenSegmentDisplayer
        port map(bcd => min_units, seg_out => HEX4);
    seg5: entity work.SevenSegmentDisplayer
        port map(bcd => min_tens, seg_out => HEX5);
    seg6: entity work.SevenSegmentDisplayer
        port map(bcd => hour_units, seg_out => HEX6);
    seg7: entity work.SevenSegmentDisplayer
        port map(bcd => hour_tens, seg_out => HEX7);
		  

end Structural;
