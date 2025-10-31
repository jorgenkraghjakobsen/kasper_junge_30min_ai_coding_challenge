// Pattern Generator with Register Control
// Supports multiple patterns:
//   0 = Color bars (default)
//   1 = Solid color (from registers)
//   2-7 = Reserved for future patterns

module pattern_gen_ctrl (
    input wire clk_pixel,
    input wire resetb,
    input wire video_active,
    input wire [9:0] h_count,
    input wire [9:0] v_count,

    // Pattern control inputs
    input wire [7:0] pattern_select,
    input wire [7:0] color_red_in,
    input wire [7:0] color_green_in,
    input wire [7:0] color_blue_in,

    output reg [7:0] red,
    output reg [7:0] green,
    output reg [7:0] blue
);

// Color bar width = 640 / 8 = 80 pixels per bar
localparam BAR_WIDTH = 80;

// Color definitions (8-bit per channel)
localparam [23:0] COLOR_WHITE   = 24'hFFFFFF;
localparam [23:0] COLOR_YELLOW  = 24'hFFFF00;
localparam [23:0] COLOR_CYAN    = 24'h00FFFF;
localparam [23:0] COLOR_GREEN   = 24'h00FF00;
localparam [23:0] COLOR_MAGENTA = 24'hFF00FF;
localparam [23:0] COLOR_RED     = 24'hFF0000;
localparam [23:0] COLOR_BLUE    = 24'h0000FF;
localparam [23:0] COLOR_BLACK   = 24'h000000;

reg [23:0] current_color;
reg [23:0] colorbar_color;
reg [23:0] solid_color;

// Solid color from registers
always @(*) begin
    solid_color = {color_red_in, color_green_in, color_blue_in};
end

// Generate color bars based on horizontal position
always @(*) begin
    case (h_count / BAR_WIDTH)
        3'd0: colorbar_color = COLOR_WHITE;
        3'd1: colorbar_color = COLOR_YELLOW;
        3'd2: colorbar_color = COLOR_CYAN;
        3'd3: colorbar_color = COLOR_GREEN;
        3'd4: colorbar_color = COLOR_MAGENTA;
        3'd5: colorbar_color = COLOR_RED;
        3'd6: colorbar_color = COLOR_BLUE;
        3'd7: colorbar_color = COLOR_BLACK;
        default: colorbar_color = COLOR_BLACK;
    endcase
end

// Pattern selection
always @(*) begin
    if (video_active) begin
        case (pattern_select)
            8'd0: current_color = colorbar_color;       // Color bars
            8'd1: current_color = solid_color;          // Solid color
            default: current_color = colorbar_color;    // Default to color bars
        endcase
    end else begin
        current_color = COLOR_BLACK;  // Black during blanking
    end
end

// Output RGB values
always @(posedge clk_pixel or negedge resetb) begin
    if (!resetb) begin
        red   <= 8'd0;
        green <= 8'd0;
        blue  <= 8'd0;
    end else begin
        red   <= current_color[23:16];
        green <= current_color[15:8];
        blue  <= current_color[7:0];
    end
end

endmodule
