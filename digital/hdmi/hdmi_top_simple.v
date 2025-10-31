// HDMI Top Module - Tang Nano 20K with OSER10 Serialization
// Uses proper 10:1 serialization with OSER10 primitives
// Outputs differential TMDS signals via TLVDS_OBUF

module hdmi_top (
    input wire clk_pixel,      // 25 MHz pixel clock (250/10)
    input wire clk_serial,     // 250 MHz serial clock (EXACTLY 10x pixel clock for OSER10)
    input wire resetb,

    output wire tmds_clk_p,    // TMDS clock positive
    output wire tmds_clk_n,    // TMDS clock negative
    output wire tmds_d0_p,     // TMDS data 0 (blue + sync)
    output wire tmds_d0_n,
    output wire tmds_d1_p,     // TMDS data 1 (green)
    output wire tmds_d1_n,
    output wire tmds_d2_p,     // TMDS data 2 (red)
    output wire tmds_d2_n,

    output wire clk_pixel_out, // Pixel clock output for measurement

    // Debug outputs
    output wire debug_video_active,
    output wire debug_hsync,
    output wire debug_vsync,
    output wire [7:0] debug_red,
    output wire [7:0] debug_green,
    output wire [7:0] debug_blue
);



// Video timing signals
wire [9:0] h_count;
wire [9:0] v_count;
wire h_sync;
wire v_sync;
wire video_active;
wire new_frame;

// RGB signals from pattern generator
wire [7:0] red;
wire [7:0] green;
wire [7:0] blue;

// TMDS encoded signals
wire [9:0] tmds_red;
wire [9:0] tmds_green;
wire [9:0] tmds_blue;

// Video timing generator
video_timing_gen timing_gen_inst (
    .clk_pixel(clk_pixel),
    .resetb(resetb),
    .h_count(h_count),
    .v_count(v_count),
    .h_sync(h_sync),
    .v_sync(v_sync),
    .video_active(video_active),
    .new_frame(new_frame)
);

// Pattern generator (color bars)
pattern_gen pattern_inst (
    .clk_pixel(clk_pixel),
    .resetb(resetb),
    .video_active(video_active),
    .h_count(h_count),
    .v_count(v_count),
    .red(red),
    .green(green),
    .blue(blue)
);

// TMDS encoders for each color channel
tmds_encoder tmds_red_inst (
    .clk(clk_pixel),
    .resetb(resetb),
    .data_in(red),
    .control(2'b00),
    .video_active(video_active),
    .tmds_out(tmds_red)
);

tmds_encoder tmds_green_inst (
    .clk(clk_pixel),
    .resetb(resetb),
    .data_in(green),
    .control(2'b00),
    .video_active(video_active),
    .tmds_out(tmds_green)
);

tmds_encoder tmds_blue_inst (
    .clk(clk_pixel),
    .resetb(resetb),
    .data_in(blue),
    .control({v_sync, h_sync}),
    .video_active(video_active),
    .tmds_out(tmds_blue)
);

// Serializers using Gowin OSER10 primitives for proper 10:1 serialization
// Channel 2 (Red)
wire serial_red;
OSER10 oser_red (
    .Q(serial_red),
    .D0(tmds_red[0]),
    .D1(tmds_red[1]),
    .D2(tmds_red[2]),
    .D3(tmds_red[3]),
    .D4(tmds_red[4]),
    .D5(tmds_red[5]),
    .D6(tmds_red[6]),
    .D7(tmds_red[7]),
    .D8(tmds_red[8]),
    .D9(tmds_red[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),  // 10x pixel clock for serialization
    .RESET(!resetb)
);

// Channel 1 (Green)
wire serial_green;
OSER10 oser_green (
    .Q(serial_green),
    .D0(tmds_green[0]),
    .D1(tmds_green[1]),
    .D2(tmds_green[2]),
    .D3(tmds_green[3]),
    .D4(tmds_green[4]),
    .D5(tmds_green[5]),
    .D6(tmds_green[6]),
    .D7(tmds_green[7]),
    .D8(tmds_green[8]),
    .D9(tmds_green[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

// Channel 0 (Blue)
wire serial_blue;
OSER10 oser_blue (
    .Q(serial_blue),
    .D0(tmds_blue[0]),
    .D1(tmds_blue[1]),
    .D2(tmds_blue[2]),
    .D3(tmds_blue[3]),
    .D4(tmds_blue[4]),
    .D5(tmds_blue[5]),
    .D6(tmds_blue[6]),
    .D7(tmds_blue[7]),
    .D8(tmds_blue[8]),
    .D9(tmds_blue[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

// Clock serializer (output alternating pattern: 5 zeros, 5 ones)
wire serial_clk;
OSER10 oser_clk (
    .Q(serial_clk),
    .D0(1'b0),
    .D1(1'b0),
    .D2(1'b0),
    .D3(1'b0),
    .D4(1'b0),
    .D5(1'b1),
    .D6(1'b1),
    .D7(1'b1),
    .D8(1'b1),
    .D9(1'b1),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

// Differential output buffers using Gowin TLVDS_OBUF (True LVDS for dedicated LVDS pins)
// Tang Nano 20K HDMI pins 33-40 are dedicated true LVDS pins
TLVDS_OBUF tmds_d2_buf (
    .I(serial_red),
    .O(tmds_d2_p),
    .OB(tmds_d2_n)
);

TLVDS_OBUF tmds_d1_buf (
    .I(serial_green),
    .O(tmds_d1_p),
    .OB(tmds_d1_n)
);

TLVDS_OBUF tmds_d0_buf (
    .I(serial_blue),
    .O(tmds_d0_p),
    .OB(tmds_d0_n)
);

TLVDS_OBUF tmds_clk_buf (
    .I(serial_clk),
    .O(tmds_clk_p),
    .OB(tmds_clk_n)
);

// Output pixel clock for oscilloscope measurement
assign clk_pixel_out = clk_pixel;

// Debug outputs for LED monitoring
assign debug_video_active = video_active;
assign debug_hsync = h_sync;
assign debug_vsync = v_sync;
assign debug_red = red;
assign debug_green = green;
assign debug_blue = blue;

endmodule
