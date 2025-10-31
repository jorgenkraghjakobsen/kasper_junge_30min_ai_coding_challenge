// Video Timing Generator for 640x480@60Hz
// Pixel clock: 25.175 MHz
// H: 640 visible + 16 front porch + 96 sync + 48 back porch = 800 total
// V: 480 visible + 10 front porch + 2 sync + 33 back porch = 525 total

module video_timing_gen (
    input wire clk_pixel,      // 25.175 MHz pixel clock
    input wire resetb,

    output reg [9:0] h_count,  // Horizontal pixel counter (0-799)
    output reg [9:0] v_count,  // Vertical line counter (0-524)
    output reg h_sync,         // Horizontal sync pulse
    output reg v_sync,         // Vertical sync pulse
    output wire video_active,  // High when in visible area
    output wire new_frame      // Pulse at start of new frame
);

// VGA 640x480@60Hz timing parameters
localparam H_VISIBLE    = 640;
localparam H_FRONT      = 16;
localparam H_SYNC       = 96;
localparam H_BACK       = 48;
localparam H_TOTAL      = 800;  // H_VISIBLE + H_FRONT + H_SYNC + H_BACK

localparam V_VISIBLE    = 480;
localparam V_FRONT      = 10;
localparam V_SYNC       = 2;
localparam V_BACK       = 33;
localparam V_TOTAL      = 525;  // V_VISIBLE + V_FRONT + V_SYNC + V_BACK

// Sync pulse positions
localparam H_SYNC_START = H_VISIBLE + H_FRONT;
localparam H_SYNC_END   = H_SYNC_START + H_SYNC;
localparam V_SYNC_START = V_VISIBLE + V_FRONT;
localparam V_SYNC_END   = V_SYNC_START + V_SYNC;

// Horizontal counter
always @(posedge clk_pixel or negedge resetb) begin
    if (!resetb) begin
        h_count <= 10'd0;
    end else begin
        if (h_count == H_TOTAL - 1)
            h_count <= 10'd0;
        else
            h_count <= h_count + 10'd1;
    end
end

// Vertical counter
always @(posedge clk_pixel or negedge resetb) begin
    if (!resetb) begin
        v_count <= 10'd0;
    end else begin
        if (h_count == H_TOTAL - 1) begin
            if (v_count == V_TOTAL - 1)
                v_count <= 10'd0;
            else
                v_count <= v_count + 10'd1;
        end
    end
end

// Sync signals (active low for VGA)
always @(posedge clk_pixel or negedge resetb) begin
    if (!resetb) begin
        h_sync <= 1'b1;
        v_sync <= 1'b1;
    end else begin
        h_sync <= ~((h_count >= H_SYNC_START) && (h_count < H_SYNC_END));
        v_sync <= ~((v_count >= V_SYNC_START) && (v_count < V_SYNC_END));
    end
end

// Video active signal (high during visible area)
assign video_active = (h_count < H_VISIBLE) && (v_count < V_VISIBLE);

// New frame pulse (one clock cycle at start of frame)
assign new_frame = (h_count == 0) && (v_count == 0);

endmodule
