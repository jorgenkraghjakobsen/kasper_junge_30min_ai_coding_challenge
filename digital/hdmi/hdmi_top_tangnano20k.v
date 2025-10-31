// Complete HDMI Demo Top-Level for Tang Nano 20K
// Integrates: PLL + Clock Divider + VGA Timing + Pattern Gen + HDMI Output
//
// Architecture:
//   1. PLL: 27 MHz → 126 MHz (5x serialization clock)
//   2. Divide-by-5: 126 MHz → 25.2 MHz pixel clock
//   3. VGA timing generator: Creates h/v sync and video_active signals
//   4. Pattern generator: Creates color bar test pattern
//   5. HDMI output: TMDS encoding + OSER10 serialization + LVDS25 output
//
// Hardware: Tang Nano 20K (GW2AR-18C)
// Display: 640x480@60Hz via HDMI

`default_nettype none

module hdmi_top_tangnano20k (
    input wire clk,              // 27 MHz onboard clock
    input wire btn_s1_resetb,    // Button S1 (active high when pressed on Tang Nano 20K)
    input wire btn_s2,           // Button S2 (unused)

    // HDMI outputs (LVDS25 differential)
    output wire tmds_clk_p,
    output wire tmds_clk_n,
    output wire tmds_d0_p,       // Blue channel
    output wire tmds_d0_n,
    output wire tmds_d1_p,       // Green channel
    output wire tmds_d1_n,
    output wire tmds_d2_p,       // Red channel
    output wire tmds_d2_n,

    // Debug outputs
    output wire [5:0] debug_led, // Debug LEDs (active LOW)
    output wire pll_lock_led,    // PLL lock indicator
    output wire clk_test_out     // Clock test output
);

    // ========================================
    // CLOCK GENERATION
    // PLL: 27 MHz → 126 MHz (5x serialization clock)
    // ========================================

    wire clk_5x;                 // 126 MHz from PLL
    wire pll_lock;               // PLL locked indicator

    // Instantiate PLL
    pll_126mhz_5x pll_inst (
        .clk_in(clk),            // 27 MHz input
        .rst_n(1'b1),            // Always enabled (PLL has internal startup)
        .clk_5x(clk_5x),         // 126 MHz output
        .pll_lock(pll_lock)
    );

    // ========================================
    // DIVIDE-BY-5 CLOCK DIVIDER
    // Creates 25.2 MHz pixel clock from 126 MHz
    // ========================================

    reg [2:0] div_count = 0;
    reg clk_pixel = 0;

    always @(posedge clk_5x) begin
        if (div_count == 4) begin
            div_count <= 0;
        end else begin
            div_count <= div_count + 1;
        end

        // Generate clock with ~40% duty cycle for proper divide-by-5
        clk_pixel <= (div_count < 2);
    end

    // ========================================
    // RESET SYNCHRONIZATION
    // Tang Nano 20K: btn_s1 pulls HIGH when pressed
    // Need to invert to get active-high resetb signal
    // ========================================

    wire btn_s1_pressed = btn_s1_resetb;  // HIGH when pressed
    wire resetb_raw = ~btn_s1_pressed & pll_lock;  // Active high reset

    // Synchronize reset to pixel clock domain
    reg resetb_sync1 = 0;
    reg resetb_sync2 = 0;

    always @(posedge clk_pixel or negedge resetb_raw) begin
        if (!resetb_raw) begin
            resetb_sync1 <= 1'b0;
            resetb_sync2 <= 1'b0;
        end else begin
            resetb_sync1 <= 1'b1;
            resetb_sync2 <= resetb_sync1;
        end
    end

    wire resetb = resetb_sync2;

    // ========================================
    // VIDEO TIMING GENERATOR
    // Generates VGA 640x480@60Hz timing signals
    // ========================================

    wire [9:0] h_count;
    wire [9:0] v_count;
    wire h_sync;
    wire v_sync;
    wire video_active;
    wire new_frame;

    video_timing_gen timing_gen (
        .clk_pixel(clk_pixel),
        .resetb(resetb),
        .h_count(h_count),
        .v_count(v_count),
        .h_sync(h_sync),
        .v_sync(v_sync),
        .video_active(video_active),
        .new_frame(new_frame)
    );

    // ========================================
    // PATTERN GENERATOR
    // Creates 8 vertical color bars test pattern
    // ========================================

    wire [7:0] red;
    wire [7:0] green;
    wire [7:0] blue;

    pattern_gen pattern (
        .clk_pixel(clk_pixel),
        .resetb(resetb),
        .video_active(video_active),
        .h_count(h_count),
        .v_count(v_count),
        .red(red),
        .green(green),
        .blue(blue)
    );

    // ========================================
    // HDMI OUTPUT MODULE
    // TMDS encoding + OSER10 serialization + ELVDS_OBUF
    // ========================================

    hdmi_output_5x hdmi_output (
        .clk_pixel(clk_pixel),
        .clk_5x(clk_5x),
        .rst_n(resetb),
        // VGA inputs
        .hsync(h_sync),
        .vsync(v_sync),
        .red(red),
        .green(green),
        .blue(blue),
        .video_active(video_active),
        // HDMI differential outputs
        .tmds_clk_p(tmds_clk_p),
        .tmds_clk_n(tmds_clk_n),
        .tmds_d0_p(tmds_d0_p),
        .tmds_d0_n(tmds_d0_n),
        .tmds_d1_p(tmds_d1_p),
        .tmds_d1_n(tmds_d1_n),
        .tmds_d2_p(tmds_d2_p),
        .tmds_d2_n(tmds_d2_n)
    );

    // ========================================
    // DEBUG OUTPUTS
    // ========================================

    // Frame counter for visual feedback on LEDs
    reg [25:0] frame_counter = 0;
    always @(posedge clk_pixel) begin
        if (new_frame)
            frame_counter <= frame_counter + 1;
    end

    // Debug LEDs (active LOW on Tang Nano 20K)
    // Show frame counter to verify video is running
    assign debug_led = ~frame_counter[25:20];

    // PLL lock LED (active LOW)
    assign pll_lock_led = ~pll_lock;

    // Clock test output (pixel clock / 256 for observation)
    reg [7:0] clk_div = 0;
    always @(posedge clk_pixel) begin
        clk_div <= clk_div + 1;
    end
    assign clk_test_out = clk_div[7];

    // ========================================
    // IMPLEMENTATION NOTES
    // ========================================
    //
    // Clock domains in this design:
    //   - clk (27 MHz): Input clock, only used by PLL
    //   - clk_5x (126 MHz): Serialization clock for OSER10
    //   - clk_pixel (25.2 MHz): Pixel clock for video logic
    //
    // Reset strategy:
    //   - PLL lock gates the reset
    //   - Button S1 pressed = reset asserted
    //   - Reset synchronized to pixel clock domain
    //
    // HDMI pinout (from tangnano20k.cst):
    //   tmds_clk_p:  Pins 39,40 (LVDS25)
    //   tmds_d0_p:   Pins 37,38 (Blue + sync)
    //   tmds_d1_p:   Pins 35,36 (Green)
    //   tmds_d2_p:   Pins 33,34 (Red)

endmodule

`default_nettype wire
