// LVDS Clock Passthrough Test
// Simple test to verify LVDS differential output works
// Passes 27MHz input clock directly to LVDS output pair

module lvds_clock_test (
    input  clk,              // 27 MHz input clock (pin 4)
    input  btn_s1_resetb,    // Reset button (active high after inversion)
    output lvds_clk_test_p,  // LVDS output positive
    output lvds_clk_test_n,  // LVDS output negative
    output [5:0] debug_led   // Debug LEDs (active LOW on Tang Nano 20K)
);

    // Button inversion for Tang Nano 20K (button pulls HIGH when pressed)
    wire resetb = ~btn_s1_resetb;

    // Create buffered clock signal
    wire clk_buf;
    assign clk_buf = clk;

    // Create pseudo-differential output using regular IO pins
    // P output = clock signal
    // N output = inverted clock signal (creates differential pair)
    assign lvds_clk_test_p = clk_buf;
    assign lvds_clk_test_n = ~clk_buf;

    // Debug LED counter - blink pattern to show clock is running
    reg [25:0] led_counter = 0;
    always @(posedge clk or negedge resetb) begin
        if (!resetb) begin
            led_counter <= 0;
        end else begin
            led_counter <= led_counter + 1;
        end
    end

    // Output LED pattern (inverted for active LOW LEDs)
    // Shows running counter on LEDs to verify clock is running
    assign debug_led = ~led_counter[25:20];

endmodule
