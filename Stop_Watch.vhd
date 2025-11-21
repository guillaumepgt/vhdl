
library ieee;
use ieee.std_logic_1164.all;

entity StopWatch is
    port(
        clk_i             : in  std_logic;
        btn_center_i      : in  std_logic;
        switches_i        : in  std_logic_vector(15 downto 0);
        leds_o            : out std_logic_vector(15 downto 0);
        disp_segments_n_o : out std_logic_vector(0 to 6);
        disp_point_n_o    : out std_logic;
        disp_select_n_o   : out std_logic_vector(3 downto 0)
    );
end StopWatch;

architecture Structural of StopWatch is
    -- Declarations
    signal cycle_5ms, cycle_20ms, cycle_100ms, cycle_1sec, cycle_10sec, cycle_1min, inc_100ms : std_logic;
    signal digit, digit_100ms, digit_1sec, digit_10sec, digit_1min : integer range 0 to 9;
    signal digit_index : integer range 0 to 3;
    signal segments : std_logic_vector(0 to 6); 
begin
    -- Concurrent statements
     divider_5ms_inst : entity work.CounterModN(Behavioral)
        generic map(
            N => 500000
            )
        port map (
            clk_i => clk_i,
            reset_i => '0',
            inc_i => '1',
            value_o => open,
            cycle_o => cycle_5ms
        );
        
        divider_20ms_inst : entity work.CounterModN(Behavioral)
        generic map(
            N => 4
            )
        port map (
            clk_i => clk_i,
            reset_i => '0',
            inc_i => cycle_5ms,
            value_o => digit_index,
            cycle_o => cycle_20ms
        );
        
        divider_100ms_inst : entity work.CounterModN(Behavioral)
        generic map(
            N => 5
            )
        port map (
            clk_i => clk_i,
            reset_i => '0',
            inc_i => cycle_20ms,
            value_o => open,
            cycle_o => cycle_100ms
        );
        
        counter_10x100ms_inst : entity work.CounterModN(Behavioral)
        generic map(
            N => 10
            )
        port map (
            clk_i => clk_i,
            reset_i => btn_center_i,
            inc_i => inc_100ms,
            value_o => digit_100ms,
            cycle_o => cycle_1sec
        );
        
        counter_10x1sec_inst : entity work.CounterModN(Behavioral)
        generic map(
            N => 10
            )
        port map (
            clk_i => clk_i,
            reset_i => btn_center_i,
            inc_i => cycle_1sec,
            value_o => digit_1sec,
            cycle_o => cycle_10sec
        );
        
        counter_6x10sec_inst : entity work.CounterModN(Behavioral)
        generic map(
            N => 6
            )
        port map (
            clk_i => clk_i,
            reset_i => btn_center_i,
            inc_i => cycle_10sec,
            value_o => digit_10sec,
            cycle_o => cycle_1min
        );
        
        counter_10x1min_inst : entity work.CounterModN(Behavioral)
        generic map(
            N => 10
            )
        port map (
            clk_i => clk_i,
            reset_i => btn_center_i,
            inc_i => cycle_1min,
            value_o => digit_1min,
            cycle_o => open
        );
        
        decoder_inst : entity work.SegmentDecoder(TruthTable)
        port map(
            digit_i => digit,
            segments_o => segments
            );

    inc_100ms <= cycle_100ms and switches_i(15);
    with digit_index select
        digit <=  digit_100ms when 0,
                  digit_1sec when 1,
                  digit_10sec when 2,
                  digit_1min when 3;
    gen_disp_select : for i in 0 to 3 generate
    begin
        disp_select_n_o(i) <= '0' when digit_index = i else '1';
    end generate;
    gen_led_1sec : for i in 0 to 8 generate
    begin
        leds_o(i) <= '0' when digit_100ms<i+1 else '1';
    end generate;
    gen_led_10sec : for i in 11 to 15 generate
    begin
        leds_o(i) <= '0' when digit_1sec<i-10 else '1';
    end generate;
    disp_segments_n_o <= not segments;
    disp_point_n_o <= '1';

end Structural;
