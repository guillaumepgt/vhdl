library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity testbench is
end entity testbench;

architecture Simulation of testbench is
    -- Déclaration des signaux : stimuli et observables
    signal clk_i             : std_logic := '0';
    signal btn_center_i      : std_logic := '1';
    signal switches_i        : std_logic_vector(15 downto 0) := (others => '0');
    signal leds_o            : std_logic_vector(15 downto 0);
    signal disp_segments_n_o : std_logic_vector(0 to 6);
    signal disp_point_n_o    : std_logic;
    signal disp_select_n_o   : std_logic_vector(3 downto 0);

    constant clk_period : time := 10 ns;  -- 100 MHz
begin
    --------------------------------------------------------------------
    -- Instanciation du design à tester
    --------------------------------------------------------------------
    DUT : entity work.TapeTaupe(Structural)
        port map (
            clk_i             => clk_i,
            btn_center_i      => btn_center_i,
            switches_i        => switches_i,
            leds_o            => leds_o,
            disp_segments_n_o => disp_segments_n_o,
            disp_point_n_o    => disp_point_n_o,
            disp_select_n_o   => disp_select_n_o
        );

    --------------------------------------------------------------------
    -- Horloge infinie
    --------------------------------------------------------------------
    clk_i <= not clk_i after clk_period/2;
    
    --------------------------------------------------------------------
    -- Stimuli
    --------------------------------------------------------------------
    stim_proc : process
    begin
        -- Reset court
        btn_center_i <= '1';
        wait for 100 ns;
        btn_center_i <= '0';
        wait for 100ns;
        switches_i(5)<= '1';
        wait for 100ns;
        switches_i(5)<= '0';
        wait for 10ns;
        switches_i(7)<= '1';
        wait for 100ns;
        switches_i(7)<= '0';
        wait for 10ns;
        switches_i(0)<= '1';
        

        wait; -- garde la simulation ouverte
    end process;
end architecture Simulation;
