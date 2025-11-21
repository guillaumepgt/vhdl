library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity TapeTaupe is
    port(
        clk_i             : in  std_logic;
        btn_center_i      : in  std_logic;
        switches_i        : in  std_logic_vector(15 downto 0);
        leds_o            : out std_logic_vector(15 downto 0);
        disp_segments_n_o : out std_logic_vector(0 to 6);
        disp_point_n_o    : out std_logic;
        disp_select_n_o   : out std_logic_vector(3 downto 0)
    );
end TapeTaupe;

architecture Structural of TapeTaupe is
    -- Declarations
    signal cycle_5ms, cycle_20ms, cycle_100ms, cycle_1sec, btn_pressed, btn_true, btn_false : std_logic;
    signal digit_led, btn_index, digit_true, digit_false : natural range 0 to 15;
    signal digit_index : integer range 0 to 1;
    signal segments_true, segments_false : std_logic_vector(0 to 6);
    signal event_1, event_2, event_3 : std_logic; 
    signal compt_reg : std_logic_vector(15 downto 0) := "1010110011100001"; 

begin
    -- Concurrent statements
     compt_true : entity work.CounterModN(Behavioral)
        generic map( N => 16 )
        port map (
            clk_i => clk_i,
            reset_i => btn_center_i,
            inc_i => btn_true,
            value_o => digit_true,
            cycle_o => open
        );
        
     compt_false : entity work.CounterModN(Behavioral)
        generic map( N => 16 )
        port map (
            clk_i => clk_i,
            reset_i => btn_center_i,
            inc_i => btn_false,
            value_o => digit_false,
            cycle_o => open
        );   
     
     divider_5ms_inst : entity work.CounterModN(Behavioral)
        generic map( N => 500000 )
        port map (
            clk_i => clk_i,
            reset_i => '0',
            inc_i => '1',
            value_o => open,
            cycle_o => cycle_5ms
        );
        
        divider_20ms_inst : entity work.CounterModN(Behavioral)
        generic map( N => 4 )
        port map (
            clk_i => clk_i,
            reset_i => '0',
            inc_i => cycle_5ms,
            value_o => open,
            cycle_o => cycle_20ms
        );
        
        divider_100ms_inst : entity work.CounterModN(Behavioral)
        generic map( N => 5 )
        port map (
            clk_i => clk_i,
            reset_i => '0',
            inc_i => cycle_20ms,
            value_o => open,
            cycle_o => cycle_100ms
        );
        
        counter_10x100ms_inst : entity work.CounterModN(Behavioral)
        generic map( N => 10 )
        port map (
            clk_i => clk_i,
            reset_i => btn_center_i,
            inc_i => cycle_100ms,
            value_o => open,
            cycle_o => cycle_1sec
        );
        
        process(clk_i)
            variable feedback : std_logic;
        begin
            if rising_edge(clk_i) then
                if btn_center_i = '1' then
                    compt_reg <= "1010110011100001";
                elsif cycle_1sec = '1' then
                    feedback := compt_reg(15) xor compt_reg(13) xor compt_reg(12) xor compt_reg(10);
                    compt_reg <= compt_reg(14 downto 0) & feedback;
                end if;
            end if;
        end process;

        digit_led <= to_integer(unsigned(compt_reg(3 downto 0)));
        
        counter_led_score : entity work.CounterModN(Behavioral)
        generic map( N => 2 )
        port map (
            clk_i => clk_i,
            reset_i => '0',
            inc_i => cycle_5ms,
            value_o => digit_index,
            cycle_o => open
        );
        
        process(digit_led)
        begin
            leds_o <= "0000000000000000";
            leds_o(digit_led) <= '1';
        end process;


    
    btn_pressed <= '1' when switches_i /= "0000000000000000" else '0';
    
    process(switches_i)
    begin
        btn_index <= 0;
        for i in 0 to 15 loop
            if switches_i(i) = '1' then
                btn_index <= i;
            end if;
        end loop;
     end process;
      
    process(clk_i)
    begin
        if rising_edge(clk_i) then
            btn_true <= '0';
            btn_false <= '0';
            event_2 <= event_1;
            event_1 <= btn_pressed;
            
            if event_3 = '1' then
                if btn_index = digit_led then
                    btn_true <= '1';
                else 
                    btn_false <= '1';
                end if;
            end if;
        end if;
    end process;
    

        event_3 <= event_1 and not event_2;
        
        decoder_true : entity work.SegmentDecoder(TruthTable)
        port map(
            digit_i => digit_true,
            segments_o => segments_true
            );
            
        decoder_false : entity work.SegmentDecoder(TruthTable)
        port map(
            digit_i => digit_false,
            segments_o => segments_false
            );
            

    disp_segments_n_o <= not segments_false when digit_index=0 else not segments_true;
        
    disp_select_n_o(0) <= '1' when digit_index=0 else '0';
    disp_select_n_o(1) <= '1';
    disp_select_n_o(2) <= '1';
    disp_select_n_o(3) <= '1' when digit_index=1 else '0';
            
    disp_point_n_o <= '0';

end Structural;