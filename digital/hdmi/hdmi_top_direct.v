// Ultra-simple HDMI test - bypass OSER10 completely
// Output pixel clock directly to differential pairs to test TLVDS_OBUF

module hdmi_top (
    input wire clk_pixel,      // 25 MHz pixel clock from PLL
    input wire clk_serial,     // 250 MHz serial clock from PLL (10x pixel clock)
    input wire resetb,

    output wire tmds_clk_p,    // TMDS clock differential pair (covers both pins)
    output wire tmds_d0_p,     // TMDS data 0 differential pair
    output wire tmds_d1_p,     // TMDS data 1 differential pair
    output wire tmds_d2_p,     // TMDS data 2 differential pair

    // Debug outputs
    output wire clk_pixel_out,
    output wire debug_video_active,
    output wire debug_hsync,
    output wire debug_vsync,
    output wire [7:0] debug_red,
    output wire [7:0] debug_green,
    output wire [7:0] debug_blue
);

// Counter for slow toggling test signal
reg [23:0] counter;
always @(posedge clk_pixel or negedge resetb) begin
    if (!resetb)
        counter <= 24'd0;
    else
        counter <= counter + 24'd1;
end

// Video timing (for debug outputs only)
wire [9:0] h_count;
wire [9:0] v_count;
wire h_sync;
wire v_sync;
wire video_active;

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

// Pattern gen for debug
wire [7:0] red, green, blue;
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

// Test: Output clocks directly to differential pairs (no OSER10)
// This tests if TLVDS_OBUF works at all
// Note: Only _p signals in port list - constraints map to both pins

// Internal wires for negative outputs (not exposed as ports)
wire tmds_clk_n_int, tmds_d0_n_int, tmds_d1_n_int, tmds_d2_n_int;

// Output pixel clock directly (25 MHz)
TLVDS_OBUF tmds_clk_buf (
    .I(clk_pixel),
    .O(tmds_clk_p),
    .OB(tmds_clk_n_int)  // Connect to internal wire
);

// Output slow toggle on data channels (should see on scope)
TLVDS_OBUF tmds_d0_buf (
    .I(counter[20]),  // Toggles every ~0.04s
    .O(tmds_d0_p),
    .OB(tmds_d0_n_int)
);

TLVDS_OBUF tmds_d1_buf (
    .I(counter[21]),  // Toggles every ~0.08s
    .O(tmds_d1_p),
    .OB(tmds_d1_n_int)
);

TLVDS_OBUF tmds_d2_buf (
    .I(counter[22]),  // Toggles every ~0.16s
    .O(tmds_d2_p),
    .OB(tmds_d2_n_int)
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
