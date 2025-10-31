// HDMI ELVDS_OBUF Test
// Tests ELVDS_OBUF primitive on actual HDMI pins (39/40)
// Uses (* keep *) attribute to prevent Yosys from optimizing away the primitive

module hdmi_elvds_test (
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

    // Instantiate ELVDS_OBUF primitive exactly as shown in Apicula docs
    // Use (* keep *) to prevent optimization
    (* keep *) ELVDS_OBUF elvds_obuf_inst (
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
    // Shows running counter on LEDs to verify clock is running
    assign debug_led = ~led_counter[25:20];

endmodule
