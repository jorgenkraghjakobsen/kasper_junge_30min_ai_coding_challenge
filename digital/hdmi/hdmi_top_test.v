// HDMI Test Module - Sends known TMDS control codes without encoder
// This bypasses the complex TMDS encoder to test if OSER10 and differential outputs work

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

// Video timing signals
wire [9:0] h_count;
wire [9:0] v_count;
wire h_sync;
wire v_sync;
wire video_active;
wire new_frame;

// RGB signals from pattern generator (for debug only)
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
    .new_frame(new_frame)
);

// Pattern generator (for debug signals only)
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

// Instead of TMDS encoder, send known control codes and simple data patterns
// TMDS control codes (these are the standard values):
// CTL0 (h_sync=0, v_sync=0): 10'b1101010100
// CTL1 (h_sync=1, v_sync=0): 10'b0010101011
// CTL2 (h_sync=0, v_sync=1): 10'b0101010100
// CTL3 (h_sync=1, v_sync=1): 10'b1010101011

reg [9:0] tmds_blue_simple;
reg [9:0] tmds_green_simple;
reg [9:0] tmds_red_simple;

// During blanking: send control codes on blue channel, zeros on red/green
// During video: send simple alternating pattern (for testing)
always @(*) begin
    if (!video_active) begin
        // Blanking period - send control codes
        case ({v_sync, h_sync})
            2'b00: tmds_blue_simple = 10'b1101010100;  // CTL0
            2'b01: tmds_blue_simple = 10'b0010101011;  // CTL1
            2'b10: tmds_blue_simple = 10'b0101010100;  // CTL2
            2'b11: tmds_blue_simple = 10'b1010101011;  // CTL3
        endcase
        tmds_green_simple = 10'b0000000000;  // Zero during blanking
        tmds_red_simple   = 10'b0000000000;  // Zero during blanking
    end else begin
        // Active video - send simple test pattern
        // Alternate between all 1s and all 0s every 8 pixels
        if (h_count[3]) begin
            tmds_blue_simple  = 10'b1111111111;
            tmds_green_simple = 10'b1111111111;
            tmds_red_simple   = 10'b1111111111;
        end else begin
            tmds_blue_simple  = 10'b0000000000;
            tmds_green_simple = 10'b0000000000;
            tmds_red_simple   = 10'b0000000000;
        end
    end
end

// Serializers using Gowin OSER10 primitives
// Channel 2 (Red)
wire serial_red;
OSER10 oser_red (
    .Q(serial_red),
    .D0(tmds_red_simple[0]),
    .D1(tmds_red_simple[1]),
    .D2(tmds_red_simple[2]),
    .D3(tmds_red_simple[3]),
    .D4(tmds_red_simple[4]),
    .D5(tmds_red_simple[5]),
    .D6(tmds_red_simple[6]),
    .D7(tmds_red_simple[7]),
    .D8(tmds_red_simple[8]),
    .D9(tmds_red_simple[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

// Channel 1 (Green)
wire serial_green;
OSER10 oser_green (
    .Q(serial_green),
    .D0(tmds_green_simple[0]),
    .D1(tmds_green_simple[1]),
    .D2(tmds_green_simple[2]),
    .D3(tmds_green_simple[3]),
    .D4(tmds_green_simple[4]),
    .D5(tmds_green_simple[5]),
    .D6(tmds_green_simple[6]),
    .D7(tmds_green_simple[7]),
    .D8(tmds_green_simple[8]),
    .D9(tmds_green_simple[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

// Channel 0 (Blue + sync)
wire serial_blue;
OSER10 oser_blue (
    .Q(serial_blue),
    .D0(tmds_blue_simple[0]),
    .D1(tmds_blue_simple[1]),
    .D2(tmds_blue_simple[2]),
    .D3(tmds_blue_simple[3]),
    .D4(tmds_blue_simple[4]),
    .D5(tmds_blue_simple[5]),
    .D6(tmds_blue_simple[6]),
    .D7(tmds_blue_simple[7]),
    .D8(tmds_blue_simple[8]),
    .D9(tmds_blue_simple[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

// Clock serializer (output 5 '1's and 5 '0's per pixel clock)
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

// Differential output buffers using Gowin TLVDS_OBUF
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

// Debug outputs
assign debug_video_active = video_active;
assign debug_hsync = h_sync;
assign debug_vsync = v_sync;
assign debug_red = red;
assign debug_green = green;
assign debug_blue = blue;

endmodule
