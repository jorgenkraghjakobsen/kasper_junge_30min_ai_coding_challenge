// Simple HDMI Test Module
// Outputs a simple test pattern to verify OSER10 and TLVDS_OBUF are working
// Should output alternating patterns visible on oscilloscope

module hdmi_top (
    input wire clk_pixel,      // 27 MHz pixel clock
    input wire clk_serial,     // 270 MHz serial clock
    input wire resetb,

    output wire tmds_clk_p,
    output wire tmds_clk_n,
    output wire tmds_d0_p,
    output wire tmds_d0_n,
    output wire tmds_d1_p,
    output wire tmds_d1_n,
    output wire tmds_d2_p,
    output wire tmds_d2_n,

    output wire clk_pixel_out
);

// Test counter - creates a slow changing pattern
reg [23:0] test_counter;
always @(posedge clk_pixel or negedge resetb) begin
    if (!resetb)
        test_counter <= 24'd0;
    else
        test_counter <= test_counter + 24'd1;
end

// Generate test patterns that change slowly
// Use upper bits so we can see changes on scope
wire [9:0] test_pattern_0 = {10{test_counter[20]}};  // Toggles every 2^20 clocks (~0.04s @ 27MHz)
wire [9:0] test_pattern_1 = {10{test_counter[21]}};
wire [9:0] test_pattern_2 = {10{test_counter[22]}};
wire [9:0] test_pattern_clk = 10'b0000011111;  // Static 5 zeros, 5 ones

// Serializers for test patterns
wire serial_d0, serial_d1, serial_d2, serial_clk;

OSER10 oser_d0 (
    .Q(serial_d0),
    .D0(test_pattern_0[0]),
    .D1(test_pattern_0[1]),
    .D2(test_pattern_0[2]),
    .D3(test_pattern_0[3]),
    .D4(test_pattern_0[4]),
    .D5(test_pattern_0[5]),
    .D6(test_pattern_0[6]),
    .D7(test_pattern_0[7]),
    .D8(test_pattern_0[8]),
    .D9(test_pattern_0[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

OSER10 oser_d1 (
    .Q(serial_d1),
    .D0(test_pattern_1[0]),
    .D1(test_pattern_1[1]),
    .D2(test_pattern_1[2]),
    .D3(test_pattern_1[3]),
    .D4(test_pattern_1[4]),
    .D5(test_pattern_1[5]),
    .D6(test_pattern_1[6]),
    .D7(test_pattern_1[7]),
    .D8(test_pattern_1[8]),
    .D9(test_pattern_1[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

OSER10 oser_d2 (
    .Q(serial_d2),
    .D0(test_pattern_2[0]),
    .D1(test_pattern_2[1]),
    .D2(test_pattern_2[2]),
    .D3(test_pattern_2[3]),
    .D4(test_pattern_2[4]),
    .D5(test_pattern_2[5]),
    .D6(test_pattern_2[6]),
    .D7(test_pattern_2[7]),
    .D8(test_pattern_2[8]),
    .D9(test_pattern_2[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

OSER10 oser_clk (
    .Q(serial_clk),
    .D0(test_pattern_clk[0]),
    .D1(test_pattern_clk[1]),
    .D2(test_pattern_clk[2]),
    .D3(test_pattern_clk[3]),
    .D4(test_pattern_clk[4]),
    .D5(test_pattern_clk[5]),
    .D6(test_pattern_clk[6]),
    .D7(test_pattern_clk[7]),
    .D8(test_pattern_clk[8]),
    .D9(test_pattern_clk[9]),
    .PCLK(clk_pixel),
    .FCLK(clk_serial),
    .RESET(!resetb)
);

// Differential output buffers
TLVDS_OBUF buf_d0 (
    .I(serial_d0),
    .O(tmds_d0_p),
    .OB(tmds_d0_n)
);

TLVDS_OBUF buf_d1 (
    .I(serial_d1),
    .O(tmds_d1_p),
    .OB(tmds_d1_n)
);

TLVDS_OBUF buf_d2 (
    .I(serial_d2),
    .O(tmds_d2_p),
    .OB(tmds_d2_n)
);

TLVDS_OBUF buf_clk (
    .I(serial_clk),
    .O(tmds_clk_p),
    .OB(tmds_clk_n)
);

// Output pixel clock for measurement
assign clk_pixel_out = clk_pixel;

endmodule
