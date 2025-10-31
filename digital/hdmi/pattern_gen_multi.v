// Enhanced Pattern Generator with Multiple Test Patterns
// Generates various test patterns for HDMI display verification
module pattern_gen (
    input wire clk_pixel,
    input wire resetb,
    input wire video_active,
    input wire [10:0] h_count,
    input wire [9:0] v_count,
    output reg [7:0] red,
    output reg [7:0] green,
    output reg [7:0] blue
);

    // Pattern selection (can be changed via parameter or input)
    // 0: Vertical color bars (8 colors)
    // 1: Horizontal color bars
    // 2: RGB gradient
    // 3: Checkerboard
    // 4: Moving color bars
    parameter PATTERN_SELECT = 1;
    
    // Counter for animated patterns
    reg [23:0] frame_counter = 0;
    
    always @(posedge clk_pixel) begin
        if (!resetb) begin
            frame_counter <= 0;
        end else if (h_count == 0 && v_count == 0) begin
            frame_counter <= frame_counter + 1;
        end
    end
    
    // Pattern generation
    always @(posedge clk_pixel) begin
        if (!resetb) begin
            red <= 8'h00;
            green <= 8'h00;
            blue <= 8'h00;
        end else if (!video_active) begin
            // Blanking period - output black
            red <= 8'h00;
            green <= 8'h00;
            blue <= 8'h00;
        end else begin
            case (PATTERN_SELECT)
                // Pattern 0: Vertical Color Bars (8 standard colors)
                0: begin
                    case (h_count[9:7])  // Divide 640 pixels into 8 sections (80 pixels each)
                        3'd0: begin red <= 8'hFF; green <= 8'hFF; blue <= 8'hFF; end  // White
                        3'd1: begin red <= 8'hFF; green <= 8'hFF; blue <= 8'h00; end  // Yellow
                        3'd2: begin red <= 8'h00; green <= 8'hFF; blue <= 8'hFF; end  // Cyan
                        3'd3: begin red <= 8'h00; green <= 8'hFF; blue <= 8'h00; end  // Green
                        3'd4: begin red <= 8'hFF; green <= 8'h00; blue <= 8'hFF; end  // Magenta
                        3'd5: begin red <= 8'hFF; green <= 8'h00; blue <= 8'h00; end  // Red
                        3'd6: begin red <= 8'h00; green <= 8'h00; blue <= 8'hFF; end  // Blue
                        3'd7: begin red <= 8'h00; green <= 8'h00; blue <= 8'h00; end  // Black
                    endcase
                end
                
                // Pattern 1: Horizontal Color Bars
                1: begin
                    case (v_count[8:6])  // Divide 480 pixels into 8 sections (60 pixels each)
                        3'd0: begin red <= 8'hFF; green <= 8'hFF; blue <= 8'hFF; end  // White
                        3'd1: begin red <= 8'hFF; green <= 8'hFF; blue <= 8'h00; end  // Yellow
                        3'd2: begin red <= 8'h00; green <= 8'hFF; blue <= 8'hFF; end  // Cyan
                        3'd3: begin red <= 8'h00; green <= 8'hFF; blue <= 8'h00; end  // Green
                        3'd4: begin red <= 8'hFF; green <= 8'h00; blue <= 8'hFF; end  // Magenta
                        3'd5: begin red <= 8'hFF; green <= 8'h00; blue <= 8'h00; end  // Red
                        3'd6: begin red <= 8'h00; green <= 8'h00; blue <= 8'hFF; end  // Blue
                        3'd7: begin red <= 8'h00; green <= 8'h00; blue <= 8'h00; end  // Black
                    endcase
                end
                
                // Pattern 2: RGB Gradient
                2: begin
                    red   <= h_count[9:2];  // Horizontal red gradient
                    green <= v_count[8:1];  // Vertical green gradient
                    blue  <= (h_count[9:2] + v_count[8:1]) >> 1;  // Diagonal blue gradient
                end
                
                // Pattern 3: Checkerboard (32x32 pixel squares)
                3: begin
                    if ((h_count[5] ^ v_count[5]) == 1'b1) begin
                        red <= 8'hFF;
                        green <= 8'hFF;
                        blue <= 8'hFF;
                    end else begin
                        red <= 8'h00;
                        green <= 8'h00;
                        blue <= 8'h00;
                    end
                end
                
                // Pattern 4: Animated Moving Color Bars
                4: begin
                    case (((h_count + frame_counter[7:0]) >> 7) & 3'd7)
                        3'd0: begin red <= 8'hFF; green <= 8'hFF; blue <= 8'hFF; end  // White
                        3'd1: begin red <= 8'hFF; green <= 8'hFF; blue <= 8'h00; end  // Yellow
                        3'd2: begin red <= 8'h00; green <= 8'hFF; blue <= 8'hFF; end  // Cyan
                        3'd3: begin red <= 8'h00; green <= 8'hFF; blue <= 8'h00; end  // Green
                        3'd4: begin red <= 8'hFF; green <= 8'h00; blue <= 8'hFF; end  // Magenta
                        3'd5: begin red <= 8'hFF; green <= 8'h00; blue <= 8'h00; end  // Red
                        3'd6: begin red <= 8'h00; green <= 8'h00; blue <= 8'hFF; end  // Blue
                        3'd7: begin red <= 8'h00; green <= 8'h00; blue <= 8'h00; end  // Black
                    endcase
                end
                
                // Default: Vertical color bars
                default: begin
                    case (h_count[9:7])
                        3'd0: begin red <= 8'hFF; green <= 8'hFF; blue <= 8'hFF; end
                        3'd1: begin red <= 8'hFF; green <= 8'hFF; blue <= 8'h00; end
                        3'd2: begin red <= 8'h00; green <= 8'hFF; blue <= 8'hFF; end
                        3'd3: begin red <= 8'h00; green <= 8'hFF; blue <= 8'h00; end
                        3'd4: begin red <= 8'hFF; green <= 8'h00; blue <= 8'hFF; end
                        3'd5: begin red <= 8'hFF; green <= 8'h00; blue <= 8'h00; end
                        3'd6: begin red <= 8'h00; green <= 8'h00; blue <= 8'hFF; end
                        3'd7: begin red <= 8'h00; green <= 8'h00; blue <= 8'h00; end
                    endcase
                end
            endcase
        end
    end

endmodule