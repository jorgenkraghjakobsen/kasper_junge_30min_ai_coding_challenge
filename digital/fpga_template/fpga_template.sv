// Boiler plate for a midsize fpga project
//

import fpga_template_pkg::*;

module fpga_template_top
    (
    input   clk,
    
    //---UART----------
    input   uart_rx,    // Pin 70 - RX from USB/FTDI
    output  uart_tx,    // Pin 69 - TX to USB/FTDI
    
    //---PWM-----------
    output pwm_out,
    //---Debug---------
    output  [5:0] debug_led,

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

//--------------------------------------------------------------------------------------------------------
// Register bank structs
//--------------------------------------------------------------------------------------------------------
rb_sys_cfg_wire_t sys_cfg;
rb_dsp_cfg_wire_t dsp_cfg;

assign debug_led = ~sys_cfg.debug_led[5:0]; // Inverted for Tang Nano 20K active-LOW LEDs

//--------------------------------------------------------------------------------------------------------
// Clock and reset
//--------------------------------------------------------------------------------------------------------

wire hdmi_pll_locked;
// Tang Nano 20K: Button pulls HIGH when pressed (active HIGH)
wire resetb;
`ifdef TANGNANO20K
    assign resetb = ~btn_s1_resetb;   // 20K: button HIGH when pressed
`elsif TANGNANO9K
    assign resetb = btn_s1_resetb;    // 9K: button LOW when pressed, invert to get active high reset
`else
    assign resetb = ~btn_s1_resetb;   // Default to 20K behavior
`endif

//--------------------------------------------------------------------------------------------------------
// Interface signals (UART to register bank)
//--------------------------------------------------------------------------------------------------------
wire [7:0] uart_address;
wire [7:0] uart_data_write_to_reg;
wire uart_reg_en;
wire uart_write_en;
wire [1:0] uart_streamSt_mon;

//--------------------------------------------------------------------------------------------------------
// UART interface
//--------------------------------------------------------------------------------------------------------
uart_if uart_inst (
    .clk                (clk),
    .resetb             (resetb),
    .uart_rx            (uart_rx),
    .uart_tx            (uart_tx),

    .address            (uart_address),
    .data_write_to_reg  (uart_data_write_to_reg),
    .data_read_from_reg (uart_data_read_from_reg),
    .reg_en             (uart_reg_en),
    .write_en           (uart_write_en),
    .streamSt_mon       (uart_streamSt_mon)
);

//--------------------------------------------------------------------------------------------------------
// Register bank
//--------------------------------------------------------------------------------------------------------
wire [7:0] uart_data_read_from_reg;

rb_fpga_template rb_fpga_template_inst (
    .clk                (clk),
    .resetb             (resetb),
    .address            (uart_address),
    .data_write_in      (uart_data_write_to_reg),
    .data_read_out      (uart_data_read_from_reg),
    .reg_en             (uart_reg_en),
    .write_en           (uart_write_en),
    .sys_cfg            (sys_cfg),
    .dsp_cfg            (dsp_cfg)
);

//--------------------------------------------------------------------------------------------------------
// PWM module
//--------------------------------------------------------------------------------------------------------
pwm pwm_inst (
    .clock_in(clk),
    .reset(!resetb),
    .duty_cycle(sys_cfg.pwm_duty),  // 0x80 -> 50%
    .pwm_out(pwm_out)
);

//--------------------------------------------------------------------------------------------------------
// PLL for HDMI serialization
//--------------------------------------------------------------------------------------------------------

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

hdmi_top hdmi_inst (
    .clk_serial(clk_serial),
    .resetb(resetb),

    // Pattern control from register bank
    .pattern_select(sys_cfg.pattern_select),
    .color_red_in(sys_cfg.color_red),
    .color_green_in(sys_cfg.color_green),
    .color_blue_in(sys_cfg.color_blue),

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