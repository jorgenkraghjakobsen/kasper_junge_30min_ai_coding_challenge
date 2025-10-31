// Boiler plate for a midsize fpga project 
// 

 

module fpga_template_top
    (
    input   clk,
    
    //---HDMI---------- (LVDS differential outputs - _n unassigned)
    output tmds_clk_p,
    output tmds_clk_n,
    output tmds_d0_p,
    output tmds_d0_n,
    output tmds_d1_p,
    output tmds_d1_n,
    output tmds_d2_p,
    output tmds_d2_n,

    input   btn_s1_resetb,     // Button 1 input
    input   btn_s2            // Button 2 input
    );

wire hdmi_pll_locked;

//--------------------------------------------------------------------------------------------------------
// Clock and reset
//--------------------------------------------------------------------------------------------------------

// Reset button behavior differs between boards:
// Tang Nano 9K:  Button pulls LOW when pressed  (active LOW)
// Tang Nano 20K: Button pulls HIGH when pressed (active HIGH)
wire resetb;
`ifdef TANGNANO20K
    assign resetb = ~btn_s1_resetb;   // 20K: button HIGH when pressed
`elsif TANGNANO9K
    assign resetb = btn_s1_resetb;    // 9K: button LOW when pressed, invert to get active high reset
`else
    assign resetb = ~btn_s1_resetb;   // Default to 20K behavior
`endif 

wire clk_pixel;
wire clk_serial;  // 5x pixel clock for TMDS serialization

pll_126mhz_5x pll_inst (
    .clk_in(clk),
    .rst_n(resetb),
    .clk_5x(clk_serial),
    .pll_lock(hdmi_pll_locked)
);

//--------------------------------------------------------------------------------------------------------
// HDMI output module (5x serialization with OSER10)
//--------------------------------------------------------------------------------------------------------

// Serial data from HDMI module (before differential buffering)
wire tmds_clk_serial;
wire tmds_d0_serial;
wire tmds_d1_serial;
wire tmds_d2_serial;
wire clk_test_out;

hdmi_top hdmi_inst (
    .clk_pixel(clk_pixel),
    .clk_serial(clk_serial),
    .resetb(resetb),
    .tmds_clk_serial(tmds_clk_serial),
    .tmds_d0_serial(tmds_d0_serial),
    .tmds_d1_serial(tmds_d1_serial),
    .tmds_d2_serial(tmds_d2_serial)
);

//--------------------------------------------------------------------------------------------------------
// Connect serial TMDS data directly to physical HDMI LVDS outputs
// Using:
//       TLVDS_OBUF primitives on Tangnano 20K 
//       ELVDS_OBUF primitives on Tangnano 9K      
//------------------------------------------------------------------------------------------------

TLVDS_OBUF tmds_bufds_clk (
    .I(tmds_clk_serial),
    .O(tmds_clk_p),
    .OB(tmds_clk_n)
);

TLVDS_OBUF tmds_bufds_d0 (
    .I(tmds_d0_serial),
    .O(tmds_d0_p),
    .OB(tmds_d0_n)
);

TLVDS_OBUF tmds_bufds_d1 (
    .I(tmds_d1_serial),
    .O(tmds_d1_p),
    .OB(tmds_d1_n)
);

TLVDS_OBUF tmds_bufds_d2 (
    .I(tmds_d2_serial),
    .O(tmds_d2_p),
    .OB(tmds_d2_n)
);

endmodule