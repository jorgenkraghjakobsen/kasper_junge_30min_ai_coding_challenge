// HDMI Simple LVDS Test
// NO ELVDS_OBUF primitive - tools auto-generate differential from constraints
// Based on working fpga_template approach

module hdmi_simple_lvds_test (
    input  clk,              // 27 MHz input clock (pin 4)
    input  btn_s1_resetb,    // Reset button (active high after inversion)
    output hdmi_clk_p,       // HDMI clock pin positive
    output hdmi_clk_n,       // HDMI clock pin negative (unassigned - LVDS creates it)
    output [5:0] debug_led   // Debug LEDs (active LOW on Tang Nano 20K)
);

    // Button inversion for Tang Nano 20K (button pulls HIGH when pressed)
    wire resetb = ~btn_s1_resetb;

    // Just assign clock directly to LVDS output
    // No ELVDS_OBUF - constraint file IO_TYPE=LVDS25 handles differential
    assign hdmi_clk_p = clk;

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
