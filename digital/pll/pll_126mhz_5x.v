// PLL module for HDMI/VGA with 5x serialization clock
// Tang Nano 20K: 27 MHz input → 126 MHz output (5x the 25.2 MHz pixel clock)
//
// Based on working Tang Nano 9K demo - same PLL config works for both boards
// Both Tang Nano 9K and 20K use 27 MHz onboard oscillator
//
// Clock relationship:
//   - PLL outputs 126 MHz (clk_5x)
//   - Software divide-by-5 creates 25.2 MHz pixel clock
//   - OSER10 uses 5x clock with DDR (5 cycles × 2 edges = 10 bits serialization)
//
// PLL Math:
//   PFD = 27 MHz / (IDIV_SEL+1) = 27/3 = 9.0 MHz (>= 3 MHz) ✓
//   CLKOUT = 27 MHz * (FBDIV_SEL+1) / (IDIV_SEL+1) = 27*14/3 = 126 MHz
//   VCO = CLKOUT * (ODIV_SEL) = 126 * 5 = 630 MHz (in range 500-1250 MHz) ✓

module pll_126mhz_5x (
    input  wire clk_in,      // 27 MHz input clock
    input  wire rst_n,       // Active low reset
    output wire clk_5x,      // 126 MHz serial clock (5x pixel clock)
    output wire pll_lock     // PLL lock signal
);

    rPLL #(
        .FCLKIN("27"),              // Input frequency: 27 MHz
        .DEVICE("GW2AR-18C"),       // Tang Nano 20K device family
        .DYN_IDIV_SEL("false"),
        .IDIV_SEL(2),               // Input divider: 2+1 = 3, PFD = 9 MHz
        .DYN_FBDIV_SEL("false"),
        .FBDIV_SEL(13),             // Feedback divider: 13+1 = 14
        .DYN_ODIV_SEL("false"),
        .ODIV_SEL(4),               // Output divider: 5, VCO = 630 MHz
        .PSDA_SEL("0000"),
        .DYN_DA_EN("false"),
        .DUTYDA_SEL("1000"),
        .CLKOUT_FT_DIR(1'b1),
        .CLKOUTP_FT_DIR(1'b1),
        .CLKOUT_DLY_STEP(0),
        .CLKOUTP_DLY_STEP(0),
        .CLKFB_SEL("internal"),
        .CLKOUT_BYPASS("false"),
        .CLKOUTP_BYPASS("false"),
        .CLKOUTD_BYPASS("false"),
        .DYN_SDIV_SEL(2),
        .CLKOUTD_SRC("CLKOUT"),
        .CLKOUTD3_SRC("CLKOUT")
    ) rpll_inst (
        .CLKOUT(clk_5x),            // 126 MHz output
        .LOCK(pll_lock),
        .CLKOUTP(),                 // Not used
        .CLKOUTD(),                 // Not used
        .CLKOUTD3(),                // Not used
        .RESET(~rst_n),
        .RESET_P(1'b0),
        .CLKIN(clk_in),
        .CLKFB(1'b0),               // Internal feedback
        .FBDSEL(6'b0),
        .IDSEL(6'b0),
        .ODSEL(6'b0),
        .PSDA(4'b0),
        .DUTYDA(4'b0),
        .FDLY(4'b0)
    );

endmodule
