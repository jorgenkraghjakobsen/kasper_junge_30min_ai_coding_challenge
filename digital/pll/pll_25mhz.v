module pll (
    input  wire clk_in,      // 27 MHz input clock
    input  wire rst_n,       // Active low reset
    output wire clk_out,     // Pixel clock output
    output wire clk_out_10x, // Serial clock output
    output wire pll_lock     // PLL lock signal
);

    // CORRECTED: Tang Nano 20K uses 100 MHz input clock (not 27 MHz!)
    // Generate 250 MHz from PLL, divide by 10 to get 25 MHz pixel
    // This gives exactly 10:1 ratio required by OSER10
    //
    // PFD = FCLKIN / (IDIV_SEL+1) = 100/2 = 50.0 MHz (>= 3.0 MHz) ✓
    // CLKOUT = FCLKIN * (FBDIV_SEL+1) / (IDIV_SEL+1) = 100 * 5/2 = 250 MHz
    // VCO = CLKOUT * ODIV_SEL = 250 * 4 = 1000 MHz (in range 500-1250 MHz) ✓

    wire pll_clk_out;
    wire pll_lock_int;

    rPLL #(
        .FCLKIN("100.0"),        // Input frequency: 100 MHz (Tang Nano 20K default)
        .IDIV_SEL(1),            // Input divider: 1+1 = 2, PFD = 50 MHz
        .FBDIV_SEL(4),           // Feedback divider: 4+1 = 5
        .ODIV_SEL(4)             // VCO = 250*4 = 1000 MHz
    ) u_rpll (
        .CLKIN(clk_in),
        .CLKFB(1'b0),
        .RESET(~rst_n),
        .RESET_P(1'b0),
        .FBDSEL(6'b0),
        .IDSEL(6'b0),
        .ODSEL(6'b0),
        .PSDA(4'b0),
        .DUTYDA(4'b0),
        .FDLY(4'b0),
        .CLKOUT(pll_clk_out),    // 250 MHz output
        .LOCK(pll_lock_int),
        .CLKOUTP(),
        .CLKOUTD(),
        .CLKOUTD3()
    );

    // Use Gowin CLKDIV primitive to divide serial clock (like Sipeed example)
    // CLKDIV supports DIV_MODE: "2", "3.5", "4", "5"
    // We'll use DIV_MODE="5": 250 MHz / 5 = 50 MHz
    // Then divide again by 2 to get 25 MHz

    wire clk_div_50mhz;

    CLKDIV #(
        .DIV_MODE("5"),
        .GSREN("false")
    ) u_clkdiv_5 (
        .RESETN(pll_lock_int),
        .HCLKIN(pll_clk_out),  // 250 MHz in
        .CLKOUT(clk_div_50mhz), // 50 MHz out
        .CALIB(1'b1)
    );

    // Divide 50 MHz by 2 to get 25 MHz
    CLKDIV #(
        .DIV_MODE("2"),
        .GSREN("false")
    ) u_clkdiv_2 (
        .RESETN(pll_lock_int),
        .HCLKIN(clk_div_50mhz),  // 50 MHz in
        .CLKOUT(clk_out),         // 25 MHz out
        .CALIB(1'b1)
    );

    assign clk_out_10x = pll_clk_out;     // 250 MHz serial clock
    assign pll_lock = pll_lock_int;       // Ratio: 250/25 = exactly 10:1 ✓

endmodule