// HDMI Pins GPIO Test
// Tests if HDMI LVDS pins (39/40) can work as regular GPIO without ELVDS_OBUF
// Passes 27MHz clock directly to pins 39/40 using simple assign statements

module hdmi_pins_gpio_test (
    input  clk,              // 27 MHz input clock (pin 4)
    input  btn_s1_resetb,    // Reset button (active high after inversion)
    output hdmi_clk_p,       // HDMI clock pin 39 (normally LVDS P)
    output hdmi_clk_n,       // HDMI clock pin 40 (normally LVDS N)
    output [5:0] debug_led   // Debug LEDs (active LOW on Tang Nano 20K)
);

    // Button inversion for Tang Nano 20K (button pulls HIGH when pressed)
    wire resetb = ~btn_s1_resetb;

    // Create buffered clock signal
    wire clk_buf;
    assign clk_buf = clk;

    // Try using HDMI LVDS pins as regular GPIO outputs
    // P output = clock signal (pin 39)
    // N output = inverted clock signal (pin 40)
    // If this works, pins aren't truly LVDS-only
    // If this fails, we need ELVDS_OBUF
    assign hdmi_clk_p = clk_buf;
    assign hdmi_clk_n = ~clk_buf;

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
