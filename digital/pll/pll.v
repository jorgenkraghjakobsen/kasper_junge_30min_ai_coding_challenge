// PLL Wrapper Module
// Provides compatibility interface for fpga_template.sv
// Maps old 10x interface to new 5x serialization implementation
//
// NOTE: clk_out is NOT USED by the new hdmi_top.v implementation!
// The pixel clock is generated internally by hdmi_top.v via divide-by-5
// from the clk_out_10x (which is actually 5x = 126 MHz)

module pll (
    input  wire clk_in,       // 27 MHz input clock
    input  wire rst_n,        // Active low reset
    output wire clk_out,      // NOT USED - kept for compatibility
    output wire clk_out_10x,  // Actually 5x (126 MHz) - naming kept for compatibility
    output wire pll_lock      // PLL lock signal
);

    // Instantiate the actual 5x PLL
    pll_126mhz_5x pll_inst (
        .clk_in(clk_in),
        .rst_n(rst_n),
        .clk_5x(clk_out_10x),     // 126 MHz (5x) mapped to "10x" port for compatibility
        .pll_lock(pll_lock)
    );

    // clk_out not generated - hdmi_top.v creates pixel clock internally
    // Tie to ground to avoid floating signal
    assign clk_out = 1'b0;

endmodule
