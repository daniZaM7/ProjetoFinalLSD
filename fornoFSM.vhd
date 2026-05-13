library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity FornoFSM is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        
        hours_tempo_assadura        : in  std_logic_vector(5 downto 0); -- TEMPO ASSADURA
        minutes_tempo_assadura      : in  std_logic_vector(5 downto 0); -- TEMPO ASSADURA
        
        hours_hora_terminal       : in  std_logic_vector(5 downto 0); -- HORA TERMINAL
        minutes_hora_terminal     : in  std_logic_vector(5 downto 0); -- HORA TERMINAL
        
        hours_relogio       : in  std_logic_vector(5 downto 0); -- RELOGIO
        minutes_relogio     : in  std_logic_vector(5 downto 0); -- RELOGIO
        
        button       : in  std_logic; -- Botão para terminar ou reiniciar
        heat_on      : out std_logic; -- Controle das resistências
        notify_user  : out std_logic;  -- Notificação para o usuário
		  
		  reset_registers_variables : out std_logic;
		  
		  actual_state : out std_logic_vector(1 downto 0)
    );
end FornoFSM;

architecture Behavioral of FornoFSM is
    type TState is (Onn, Idle, Cook, Off);
    signal current_state, next_state : TState := Onn;
    
    signal start_time : integer;
	 signal cook_time : integer;
    signal end_time : integer;
    signal current_time : integer;

begin
    -- Processo síncrono para atualização do estado atual
    sync_proc : process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                current_state <= Onn;
            else
                current_state <= next_state;
            end if;
        end if;
    end process;

    -- Processo para cálculo dos tempos
    time_calc_proc : process(hours_tempo_assadura, minutes_tempo_assadura, hours_hora_terminal, minutes_hora_terminal, hours_relogio, minutes_relogio)
    begin
        start_time <= (to_integer(unsigned(hours_hora_terminal)) * 60 + to_integer(unsigned(minutes_hora_terminal))) - (to_integer(unsigned(hours_tempo_assadura)) * 60 + to_integer(unsigned(minutes_tempo_assadura)));
		  cook_time <= to_integer(unsigned(hours_tempo_assadura)) * 60 + to_integer(unsigned(minutes_tempo_assadura));
        end_time <= to_integer(unsigned(hours_hora_terminal)) * 60 + to_integer(unsigned(minutes_hora_terminal));
        current_time <= to_integer(unsigned(hours_relogio)) * 60 + to_integer(unsigned(minutes_relogio));
    end process;

    -- Processo combinacional para a lógica da FSM
    comb_proc : process(current_state, cook_time, start_time, end_time, current_time, button)
    begin
        heat_on <= '0';
        notify_user <= '0';
		  reset_registers_variables <= '0';

        case current_state is
            when Onn =>
					 actual_state <= "00";
                if (cook_time /= 0 and end_time /= 0) then
                    next_state <= Idle;
                else
                    next_state <= Onn;
                end if;

            when Idle =>
					 actual_state <= "01";
                if (start_time <= current_time) then
                    next_state <= Cook;
                else
                    next_state <= Idle;
                end if;

            when Cook =>
                heat_on <= '1';
					 actual_state <= "10";
                if (current_time >= end_time) then
                    next_state <= Off;
                else
                    next_state <= Cook;
                end if;

            when Off =>
				actual_state <= "11";
					 notify_user <= '1';
                if button = '1' then
						  reset_registers_variables <= '1';
                    next_state <= Onn;
					 else
						  next_state <= Off;
                end if;

            when others =>
                next_state <= Onn;
        end case;
    end process;

end Behavioral;
