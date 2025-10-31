// HDMI Output Module for Tang Nano 20K
// Uses 5x serialization with OSER10 + ELVDS_OBUF differential outputs
// Based on working Tang Nano 9K VGA demo architecture
//
// Key features:
//   - Converts VGA signals to HDMI/DVI differential outputs
//   - Uses TMDS encoding (10-bit per 8-bit RGB)
//   - OSER10 serializes with 5x clock (DDR: 5 cycles × 2 edges = 10 bits)
//   - ELVDS_OBUF creates differential LVDS25 outputs
//
// Clock requirements:
//   - clk_pixel: 25.2 MHz pixel clock
//   - clk_5x: 126 MHz serialization clock (exactly 5x pixel clock)

`default_nettype none

module hdmi_output_5x(
    input wire clk_pixel,        // 25.2 MHz pixel clock
    input wire clk_5x,           // 126 MHz TMDS clock (5x pixel clock)
    input wire rst_n,            // Active-low reset

    // VGA inputs (from pattern generator)
    input wire hsync,            // Horizontal sync (active low)
    input wire vsync,            // Vertical sync (active low)
    input wire [7:0] red,        // 8-bit red
    input wire [7:0] green,      // 8-bit green
    input wire [7:0] blue,       // 8-bit blue
    input wire video_active,     // High during active video

    // HDMI differential outputs (LVDS25)
    output wire tmds_clk_p,
    output wire tmds_clk_n,
    output wire tmds_d0_p,       // Blue channel
    output wire tmds_d0_n,
    output wire tmds_d1_p,       // Green channel
    output wire tmds_d1_n,
    output wire tmds_d2_p,       // Red channel
    output wire tmds_d2_n
);

    // VGA sync to TMDS control signals (active high for encoder)
    wire hsync_pulse = !hsync;  // Convert active-low to active-high
    wire vsync_pulse = !vsync;

    // TMDS encoded outputs (10-bit)
    wire [9:0] red_tmds, green_tmds, blue_tmds;

    // TMDS Encoders - convert 8-bit RGB + sync to 10-bit TMDS
    tmds_encoder enc_red (
        .clk(clk_pixel),
        .resetb(rst_n),
        .data_in(red),
        .control(2'b00),
        .video_active(video_active),
        .tmds_out(red_tmds)
    );

    tmds_encoder enc_green (
        .clk(clk_pixel),
        .resetb(rst_n),
        .data_in(green),
        .control(2'b00),
        .video_active(video_active),
        .tmds_out(green_tmds)
    );

    tmds_encoder enc_blue (
        .clk(clk_pixel),
        .resetb(rst_n),
        .data_in(blue),
        .control({vsync_pulse, hsync_pulse}),  // Sync embedded in blue channel
        .video_active(video_active),
        .tmds_out(blue_tmds)
    );

    // Serialized TMDS data outputs
    wire tmds_data_red;
    wire tmds_data_green;
    wire tmds_data_blue;
    wire tmds_clock;

    // OSER10 Serializers - convert 10-bit parallel to high-speed serial
    // Uses 5x clock with DDR mode: 5 clock cycles × 2 edges = 10 bits
    //
    // OSER10 parameters:
    //   GSREN="false" - Disable global set/reset
    //   LSREN="true"  - Enable local set/reset

    OSER10 #(
        .GSREN("false"),
        .LSREN("true")
    ) ser_red (
        .Q(tmds_data_red),
        .D0(red_tmds[0]), .D1(red_tmds[1]), .D2(red_tmds[2]), .D3(red_tmds[3]), .D4(red_tmds[4]),
        .D5(red_tmds[5]), .D6(red_tmds[6]), .D7(red_tmds[7]), .D8(red_tmds[8]), .D9(red_tmds[9]),
        .PCLK(clk_pixel),     // Parallel clock (25.2 MHz)
        .FCLK(clk_5x),        // Fast serial clock (126 MHz)
        .RESET(1'b0)
    );

    OSER10 #(
        .GSREN("false"),
        .LSREN("true")
    ) ser_green (
        .Q(tmds_data_green),
        .D0(green_tmds[0]), .D1(green_tmds[1]), .D2(green_tmds[2]), .D3(green_tmds[3]), .D4(green_tmds[4]),
        .D5(green_tmds[5]), .D6(green_tmds[6]), .D7(green_tmds[7]), .D8(green_tmds[8]), .D9(green_tmds[9]),
        .PCLK(clk_pixel),
        .FCLK(clk_5x),
        .RESET(1'b0)
    );

    OSER10 #(
        .GSREN("false"),
        .LSREN("true")
    ) ser_blue (
        .Q(tmds_data_blue),
        .D0(blue_tmds[0]), .D1(blue_tmds[1]), .D2(blue_tmds[2]), .D3(blue_tmds[3]), .D4(blue_tmds[4]),
        .D5(blue_tmds[5]), .D6(blue_tmds[6]), .D7(blue_tmds[7]), .D8(blue_tmds[8]), .D9(blue_tmds[9]),
        .PCLK(clk_pixel),
        .FCLK(clk_5x),
        .RESET(1'b0)
    );

    // TMDS clock serializer - outputs 5 zeros, 5 ones pattern
    // This creates a clock signal at pixel clock rate when serialized
    OSER10 #(
        .GSREN("false"),
        .LSREN("true")
    ) ser_clock (
        .Q(tmds_clock),
        .D0(1'b0), .D1(1'b0), .D2(1'b0), .D3(1'b0), .D4(1'b0),
        .D5(1'b1), .D6(1'b1), .D7(1'b1), .D8(1'b1), .D9(1'b1),
        .PCLK(clk_pixel),
        .FCLK(clk_5x),
        .RESET(1'b0)
    );

    // Differential output buffers (LVDS25 for Tang Nano 20K)
    // ELVDS_OBUF: Enhanced LVDS Output Buffer
    //   I  = single-ended input
    //   O  = positive differential output
    //   OB = negative differential output

    ELVDS_OBUF tmds_buf_clk (
        .I(tmds_clock),
        .O(tmds_clk_p),
        .OB(tmds_clk_n)
    );

    ELVDS_OBUF tmds_buf_d0 (
        .I(tmds_data_blue),
        .O(tmds_d0_p),
        .OB(tmds_d0_n)
    );

    ELVDS_OBUF tmds_buf_d1 (
        .I(tmds_data_green),
        .O(tmds_d1_p),
        .OB(tmds_d1_n)
    );

    ELVDS_OBUF tmds_buf_d2 (
        .I(tmds_data_red),
        .O(tmds_d2_p),
        .OB(tmds_d2_n)
    );

endmodule

`default_nettype wire
