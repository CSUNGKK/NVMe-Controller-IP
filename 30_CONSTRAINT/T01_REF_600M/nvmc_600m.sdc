set NVMC_CORE_PERIOD 1.667
set NVMC_CMP_PERIOD  2.000
create_clock -name PCLK_nvmc_clk -period ${NVMC_CORE_PERIOD} -waveform "0 [expr ${NVMC_CORE_PERIOD}/2]" [get_ports clk]
create_clock -name VCLK_COMB_500M_CLK -period ${NVMC_CMP_PERIOD} -waveform "0 [expr ${NVMC_CMP_PERIOD}/2]"
set_clock_groups -asynchronous -name NVMC_CLKGROUP \
    -group {PCLK_nvmc_clk} \
    -group {VCLK_COMB_500M_CLK}
set_clock_uncertainty -setup [expr 0.1 * ${NVMC_CMP_PERIOD}] [get_clocks PCLK_nvmc_clk]
set_clock_uncertainty -setup [expr 0.1 * ${NVMC_CMP_PERIOD}] [get_clocks VCLK_COMB_500M_CLK]
set_clock_uncertainty -hold  0.010 [get_clocks PCLK_nvmc_clk]
set_clock_uncertainty -hold  0.010 [get_clocks VCLK_COMB_500M_CLK]
