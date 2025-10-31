// HDMI ELVDS_OBUF Test with Blackbox Declaration
// Tells Yosys to treat ELVDS_OBUF as a blackbox primitive (don't touch it)

// Declare ELVDS_OBUF as a blackbox so Yosys doesn't optimize it away
(* blackbox *)
module ELVDS_OBUF(
    input I,
    output O,
    output OB
);
endmodule

module hdmi_elvds_blackbox_test (
    input  clk,              // 27 MHz input clock (pin 4)
    input  btn_s1_resetb,    // Reset button (active high after inversion)
    output hdmi_clk_p,       // HDMI clock pin 39 (LVDS P)
    output hdmi_clk_n,       // HDMI clock pin 40 (LVDS N)
    output [5:0] debug_led   // Debug LEDs (active LOW on Tang Nano 20K)
);

    // Button inversion for Tang Nano 20K (button pulls HIGH when pressed)
    wire resetb = ~btn_s1_resetb;

    // Create buffered clock signal
    wire clk_buf;
    assign clk_buf = clk;

    // Instantiate ELVDS_OBUF primitive
    // With blackbox declaration above, Yosys should preserve it
    ELVDS_OBUF elvds_obuf_inst (
        .I(clk_buf),      // Input: single-ended clock
        .O(hdmi_clk_p),   // Output: positive differential signal (pin 39)
        .OB(hdmi_clk_n)   // Output: negative differential signal (pin 40)
    );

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
    assign debug_led = ~led_counter[25:20];

endmodule
