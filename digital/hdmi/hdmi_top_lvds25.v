// HDMI test with LVDS25 constraints - no explicit TLVDS_OBUF
// The IO_TYPE=LVDS25 constraint handles differential conversion

module hdmi_top (
    input wire clk_pixel,      // 25 MHz pixel clock from PLL
    input wire clk_serial,     // 250 MHz serial clock from PLL (10x pixel clock)
    input wire resetb,

    output wire tmds_clk_p,    // TMDS clock differential pair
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

// Use OBUF to force signals to outputs before LVDS conversion
// LVDS25 constraint handles the differential conversion
OBUF obuf_clk (.I(clk_pixel), .O(tmds_clk_p));
OBUF obuf_d0 (.I(counter[20]), .O(tmds_d0_p));
OBUF obuf_d1 (.I(counter[21]), .O(tmds_d1_p));
OBUF obuf_d2 (.I(counter[22]), .O(tmds_d2_p));

// Debug outputs
assign clk_pixel_out = clk_pixel;
assign debug_video_active = video_active;
assign debug_hsync = h_sync;
assign debug_vsync = v_sync;
assign debug_red = red;
assign debug_green = green;
assign debug_blue = blue;

endmodule
