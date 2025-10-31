// TMDS Encoder
// Encodes 8-bit video data + 2 control bits into 10-bit TMDS symbols
// Implements DC balancing and transition minimization per DVI 1.0 spec

module tmds_encoder (
    input wire clk,
    input wire resetb,
    input wire [7:0] data_in,      // 8-bit video data
    input wire [1:0] control,      // 2-bit control (h_sync, v_sync)
    input wire video_active,       // High during active video, low during blanking

    output reg [9:0] tmds_out      // 10-bit TMDS encoded output
);

// Stage 1: XOR or XNOR encoding based on transition count
wire [8:0] q_m;
wire [3:0] n1_data;  // Number of 1s in data_in

// Count number of 1s in input data
assign n1_data = data_in[0] + data_in[1] + data_in[2] + data_in[3] +
                 data_in[4] + data_in[5] + data_in[6] + data_in[7];

// Decide whether to use XOR or XNOR based on number of 1s
wire use_xnor = (n1_data > 4'd4) || ((n1_data == 4'd4) && (data_in[0] == 1'b0));

// Generate q_m[8:0] using XOR or XNOR
assign q_m[0] = data_in[0];
assign q_m[1] = use_xnor ? (q_m[0] ~^ data_in[1]) : (q_m[0] ^ data_in[1]);
assign q_m[2] = use_xnor ? (q_m[1] ~^ data_in[2]) : (q_m[1] ^ data_in[2]);
assign q_m[3] = use_xnor ? (q_m[2] ~^ data_in[3]) : (q_m[2] ^ data_in[3]);
assign q_m[4] = use_xnor ? (q_m[3] ~^ data_in[4]) : (q_m[3] ^ data_in[4]);
assign q_m[5] = use_xnor ? (q_m[4] ~^ data_in[5]) : (q_m[4] ^ data_in[5]);
assign q_m[6] = use_xnor ? (q_m[5] ~^ data_in[6]) : (q_m[5] ^ data_in[6]);
assign q_m[7] = use_xnor ? (q_m[6] ~^ data_in[7]) : (q_m[6] ^ data_in[7]);
assign q_m[8] = use_xnor ? 1'b0 : 1'b1;

// Stage 2: DC balancing
reg signed [4:0] dc_bias;  // Running disparity counter
wire [3:0] n1_q_m;         // Number of 1s in q_m[7:0]
wire [3:0] n0_q_m;         // Number of 0s in q_m[7:0]

assign n1_q_m = q_m[0] + q_m[1] + q_m[2] + q_m[3] +
                q_m[4] + q_m[5] + q_m[6] + q_m[7];
assign n0_q_m = 4'd8 - n1_q_m;

always @(posedge clk or negedge resetb) begin
    if (!resetb) begin
        tmds_out <= 10'd0;
        dc_bias <= 5'sd0;
    end else begin
        if (!video_active) begin
            // During blanking, send control symbols
            case (control)
                2'b00: tmds_out <= 10'b1101010100;  // CTL0
                2'b01: tmds_out <= 10'b0010101011;  // CTL1
                2'b10: tmds_out <= 10'b0101010100;  // CTL2
                2'b11: tmds_out <= 10'b1010101011;  // CTL3
            endcase
            dc_bias <= 5'sd0;
        end else begin
            // During active video, encode data with DC balancing
            if ((dc_bias == 5'sd0) || (n1_q_m == n0_q_m)) begin
                // Balanced or starting condition
                if (q_m[8]) begin
                    tmds_out <= {2'b01, q_m[7:0]};
                    dc_bias <= dc_bias + $signed({1'b0, n1_q_m}) - $signed({1'b0, n0_q_m});
                end else begin
                    tmds_out <= {2'b10, ~q_m[7:0]};
                    dc_bias <= dc_bias + $signed({1'b0, n0_q_m}) - $signed({1'b0, n1_q_m});
                end
            end else begin
                if (((dc_bias > 5'sd0) && (n1_q_m > n0_q_m)) ||
                    ((dc_bias < 5'sd0) && (n0_q_m > n1_q_m))) begin
                    // Need to invert to balance
                    tmds_out <= {1'b1, q_m[8], ~q_m[7:0]};
                    dc_bias <= dc_bias + $signed({q_m[8], 1'b0}) +
                              $signed({1'b0, n0_q_m}) - $signed({1'b0, n1_q_m});
                end else begin
                    // Keep as is
                    tmds_out <= {1'b0, q_m[8:0]};
                    dc_bias <= dc_bias - $signed({~q_m[8], 1'b0}) +
                              $signed({1'b0, n1_q_m}) - $signed({1'b0, n0_q_m});
                end
            end
        end
    end
end

endmodule
