// Test HDMI pins with regular OBUF instead of TLVDS_OBUF
// This tests if the physical pins work at all

module hdmi_top (
    input wire clk_pixel,      // 25 MHz pixel clock from PLL
    input wire clk_serial,     // 250 MHz serial clock from PLL (10x pixel clock)
    input wire resetb,

    output wire tmds_clk_p,    // TMDS clock positive
    output wire tmds_clk_n,    // TMDS clock negative
    output wire tmds_d0_p,     // TMDS data 0 positive
    output wire tmds_d0_n,     // TMDS data 0 negative
    output wire tmds_d1_p,     // TMDS data 1 positive
    output wire tmds_d1_n,     // TMDS data 1 negative
    output wire tmds_d2_p,     // TMDS data 2 positive
    output wire tmds_d2_n,     // TMDS data 2 negative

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

// Test: Use regular OBUF (single-ended) instead of TLVDS_OBUF
// Output pixel clock to positive pins, ground to negative pins

// Pixel clock on positive pins
assign tmds_clk_p = clk_pixel;         // Pin 39: 25 MHz
assign tmds_d0_p = counter[20];        // Pin 37: slow toggle
assign tmds_d1_p = counter[21];        // Pin 35: slow toggle
assign tmds_d2_p = counter[22];        // Pin 33: slow toggle

// Ground on negative pins
assign tmds_clk_n = 1'b0;              // Pin 40: GND
assign tmds_d0_n = 1'b0;               // Pin 38: GND
assign tmds_d1_n = 1'b0;               // Pin 36: GND
assign tmds_d2_n = 1'b0;               // Pin 34: GND

// Debug outputs
assign clk_pixel_out = clk_pixel;
assign debug_video_active = video_active;
assign debug_hsync = h_sync;
assign debug_vsync = v_sync;
assign debug_red = red;
assign debug_green = green;
assign debug_blue = blue;

endmodule
