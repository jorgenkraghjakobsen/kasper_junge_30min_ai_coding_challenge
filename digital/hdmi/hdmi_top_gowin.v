// HDMI Top using Gowin DVI_TX IP Core
// This uses the official Gowin IP which properly handles TMDS + differential outputs

module hdmi_top (
    input wire clk_pixel,      // 25 MHz pixel clock from PLL
    input wire clk_serial,     // 250 MHz serial clock from PLL (10x pixel clock)
    input wire resetb,

    output wire tmds_clk_p,
    output wire tmds_clk_n,
    output wire tmds_d0_p,
    output wire tmds_d0_n,
    output wire tmds_d1_p,
    output wire tmds_d1_n,
    output wire tmds_d2_p,
    output wire tmds_d2_n,

    // Debug outputs
    output wire clk_pixel_out,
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

// RGB signals from pattern generator
wire [7:0] red;
wire [7:0] green;
wire [7:0] blue;

// Video timing generator
video_timing_gen timing_gen_inst (
    .clk_pixel(clk_pixel),
    .resetb(resetb),
    .h_count(h_count),
    .v_count(v_count),
    .h_sync(h_sync),
    .v_sync(v_sync),
    .video_active(video_active),
    .new_frame()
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

// Gowin DVI_TX IP Core - handles TMDS encoding and serialization
// This instantiates rgb2dvi directly to avoid macro issues
rgb2dvi_DVI_TX_Top rgb2dvi_inst (
    .I_rst_n(resetb),
    .I_serial_clk(clk_serial),   // 250 MHz
    .I_rgb_clk(clk_pixel),        // 25 MHz
    .I_rgb_vs(v_sync),
    .I_rgb_hs(h_sync),
    .I_rgb_de(video_active),
    .I_rgb_r(red),
    .I_rgb_g(green),
    .I_rgb_b(blue),
    .O_tmds_clk_p(tmds_clk_p),
    .O_tmds_clk_n(tmds_clk_n),
    .O_tmds_data_p({tmds_d2_p, tmds_d1_p, tmds_d0_p}),  // {R, G, B}
    .O_tmds_data_n({tmds_d2_n, tmds_d1_n, tmds_d0_n})
);

// Debug outputs
assign clk_pixel_out = clk_pixel;
assign debug_video_active = video_active;
assign debug_hsync = h_sync;
assign debug_vsync = v_sync;
assign debug_red = red;
assign debug_green = green;
assign debug_blue = blue;

endmodule
