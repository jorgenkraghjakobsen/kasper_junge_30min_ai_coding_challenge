// HDMI Top Module - 5x Serialization
// Integrates clock division, video timing, pattern generation, TMDS encoding, and serialization
// Uses 5x serialization with OSER10 DDR mode (5 cycles × 2 edges = 10 bits)
// Outputs HDMI/DVI compatible signals

module hdmi_top (
    input wire clk_serial,     // 126 MHz serial clock from PLL (5x pixel clock)
    input wire resetb,

    // Pattern control inputs (from register bank)
    input wire [7:0] pattern_select,
    input wire [7:0] color_red_in,
    input wire [7:0] color_green_in,
    input wire [7:0] color_blue_in,

    // Serial outputs (before differential buffering)
    // ELVDS_OBUF will be instantiated at top level
    output wire tmds_clk_serial,   // Serial clock data
    output wire tmds_d0_serial,    // Serial data 0 (blue)
    output wire tmds_d1_serial,    // Serial data 1 (green)
    output wire tmds_d2_serial    // Serial data 2 (red)
);

    // ========================================
    // DIVIDE-BY-5 CLOCK DIVIDER
    // Creates 25.2 MHz pixel clock from 126 MHz
    // ========================================

    reg [2:0] div_count = 0;
    reg clk_pixel_int = 0;

    always @(posedge clk_serial) begin
        if (div_count == 4) begin
            div_count <= 0;
        end else begin
            div_count <= div_count + 1;
        end

        // Generate clock with ~40% duty cycle for proper divide-by-5
        clk_pixel_int <= (div_count < 2);
    end

    // ========================================
    // RESET SYNCHRONIZATION
    // Synchronize reset to pixel clock domain
    // ========================================

    reg resetb_sync1 = 0;
    reg resetb_sync2 = 0;

    always @(posedge clk_pixel_int or negedge resetb) begin
        if (!resetb) begin
            resetb_sync1 <= 1'b0;
            resetb_sync2 <= 1'b0;
        end else begin
            resetb_sync1 <= 1'b1;
            resetb_sync2 <= resetb_sync1;
        end
    end

    wire resetb_pixel = resetb_sync2;

    // ========================================
    // WIRE DECLARATIONS
    // ========================================

    // Video timing signals
    wire [9:0] h_count;
    wire [9:0] v_count;
    wire h_sync;
    wire v_sync;
    wire video_active;
    wire new_frame;

    // RGB color signals from pattern generator
    wire [7:0] red;
    wire [7:0] green;
    wire [7:0] blue;

    // TMDS encoded signals
    wire [9:0] tmds_red;
    wire [9:0] tmds_green;
    wire [9:0] tmds_blue;

    // ========================================
    // VIDEO TIMING GENERATOR
    // ========================================

// Video timing generator
video_timing_gen timing_gen_inst (
    .clk_pixel(clk_pixel_int),
    .resetb(resetb_pixel),
    .h_count(h_count),
    .v_count(v_count),
    .h_sync(h_sync),
    .v_sync(v_sync),
    .video_active(video_active),
    .new_frame(new_frame)
);

    // ========================================
    // PATTERN GENERATOR (with register control)
    // ========================================

// Pattern generator with register control
pattern_gen_ctrl pattern_inst (
    .clk_pixel(clk_pixel_int),
    .resetb(resetb_pixel),
    .video_active(video_active),
    .h_count(h_count),
    .v_count(v_count),

    // Pattern control from registers
    .pattern_select(pattern_select),
    .color_red_in(color_red_in),
    .color_green_in(color_green_in),
    .color_blue_in(color_blue_in),

    .red(red),
    .green(green),
    .blue(blue)
);

    // ========================================
    // TMDS ENCODERS
    // ========================================

// TMDS encoders for each color channel
tmds_encoder tmds_red_inst (
    .clk(clk_pixel_int),
    .resetb(resetb_pixel),
    .data_in(red),
    .control(2'b00),
    .video_active(video_active),
    .tmds_out(tmds_red)
);

tmds_encoder tmds_green_inst (
    .clk(clk_pixel_int),
    .resetb(resetb_pixel),
    .data_in(green),
    .control(2'b00),
    .video_active(video_active),
    .tmds_out(tmds_green)
);

tmds_encoder tmds_blue_inst (
    .clk(clk_pixel_int),
    .resetb(resetb_pixel),
    .data_in(blue),
    .control({v_sync, h_sync}),
    .video_active(video_active),
    .tmds_out(tmds_blue)
);

    // ========================================
    // SERIALIZERS (OSER10)
    // ========================================
    // Serializers using Gowin OSER10 primitives with 5x clock
    // OSER10 in DDR mode: 5 cycles × 2 edges = 10 bits serialized

// Channel 2 (Red)
wire serial_red;
OSER10 #(
    .GSREN("false"),
    .LSREN("true")
) oser_red (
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
    .PCLK(clk_pixel_int),  // 25.2 MHz - latches parallel data
    .FCLK(clk_serial),      // 126 MHz - serializes at 5x with DDR
    .RESET(1'b0)
);

// Channel 1 (Green)
wire serial_green;
OSER10 #(
    .GSREN("false"),
    .LSREN("true")
) oser_green (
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
    .PCLK(clk_pixel_int),  // 25.2 MHz - latches parallel data
    .FCLK(clk_serial),      // 126 MHz - serializes at 5x with DDR
    .RESET(1'b0)
);

// Channel 0 (Blue)
wire serial_blue;
OSER10 #(
    .GSREN("false"),
    .LSREN("true")
) oser_blue (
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
    .PCLK(clk_pixel_int),  // 25.2 MHz - latches parallel data
    .FCLK(clk_serial),      // 126 MHz - serializes at 5x with DDR
    .RESET(1'b0)
);

// Clock serializer (output 5 '1's and 5 '0's per pixel clock)
wire serial_clk;
OSER10 #(
    .GSREN("false"),
    .LSREN("true")
) oser_clk (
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
    .PCLK(clk_pixel_int),  // 25.2 MHz - latches parallel data
    .FCLK(clk_serial),      // 126 MHz - serializes at 5x with DDR
    .RESET(1'b0)
);

// Output serial data (differential buffering done at top level)
assign tmds_d2_serial = serial_red;
assign tmds_d1_serial = serial_green;
assign tmds_d0_serial = serial_blue;
assign tmds_clk_serial = serial_clk;

endmodule
