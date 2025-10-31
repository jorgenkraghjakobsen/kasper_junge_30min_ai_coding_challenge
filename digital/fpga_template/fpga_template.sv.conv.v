// removed package "fpga_template_pkg"
// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:4:1
// removed ["import fpga_template_pkg::*;"]
module fpga_template_top (
	clk,
	uart_rx,
	uart_tx,
	pwm_out,
	debug_led,
	tmds_clk_p,
	tmds_clk_n,
	tmds_d0_p,
	tmds_d0_n,
	tmds_d1_p,
	tmds_d1_n,
	tmds_d2_p,
	tmds_d2_n,
	clk_test_out,
	pll_lock_led,
	clk_in_test,
	btn_s1_resetb,
	btn_s2
);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:8:5
	input clk;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:11:5
	input uart_rx;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:12:5
	output wire uart_tx;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:15:5
	output wire pwm_out;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:17:5
	output wire [5:0] debug_led;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:20:5
	output wire tmds_clk_p;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:21:5
	output wire tmds_clk_n;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:22:5
	output wire tmds_d0_p;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:23:5
	output wire tmds_d0_n;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:24:5
	output wire tmds_d1_p;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:25:5
	output wire tmds_d1_n;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:26:5
	output wire tmds_d2_p;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:27:5
	output wire tmds_d2_n;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:30:5
	output wire clk_test_out;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:31:5
	output wire pll_lock_led;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:32:5
	output wire clk_in_test;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:34:5
	input btn_s1_resetb;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:35:5
	input btn_s2;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:38:1
	wire hdmi_pll_locked;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:41:1
	wire hdmi_video_active;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:42:1
	wire hdmi_hsync;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:43:1
	wire hdmi_vsync;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:44:1
	wire [7:0] hdmi_red;
	wire [7:0] hdmi_green;
	wire [7:0] hdmi_blue;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:48:1
	reg debug_mux_out;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:50:1
	wire clk_pixel;
	wire clk_serial;
	wire resetb;
	// removed localparam type fpga_template_pkg_rb_sys_cfg_wire_t
	wire [42:0] sys_cfg;
	always @(*)
		// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:51:5
		case (sys_cfg[35:32])
			4'd0:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:52:16
				debug_mux_out = clk;
			4'd1:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:53:16
				debug_mux_out = clk_pixel;
			4'd2:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:54:16
				debug_mux_out = clk_serial;
			4'd3:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:55:16
				debug_mux_out = hdmi_pll_locked;
			4'd4:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:56:16
				debug_mux_out = resetb;
			4'd5:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:57:16
				debug_mux_out = hdmi_video_active;
			4'd6:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:58:16
				debug_mux_out = hdmi_hsync;
			4'd7:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:59:16
				debug_mux_out = hdmi_vsync;
			4'd8:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:60:16
				debug_mux_out = hdmi_red[7];
			4'd9:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:61:16
				debug_mux_out = hdmi_green[7];
			4'd10:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:62:16
				debug_mux_out = hdmi_blue[7];
			4'd11:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:63:16
				debug_mux_out = hdmi_red[0];
			4'd12:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:64:16
				debug_mux_out = hdmi_green[0];
			4'd13:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:65:16
				debug_mux_out = hdmi_blue[0];
			4'd14:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:66:16
				debug_mux_out = 1'b0;
			4'd15:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:67:16
				debug_mux_out = 1'b1;
			default:
				// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:68:18
				debug_mux_out = clk;
		endcase
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:73:1
	assign debug_led = ~sys_cfg[31-:8];
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:76:1
	assign pll_lock_led = debug_mux_out;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:77:1
	assign clk_test_out = clk_pixel;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:78:1
	assign clk_in_test = clk;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:87:1
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:89:5
	assign resetb = ~btn_s1_resetb;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:101:1
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:102:1
	// removed localparam type fpga_template_pkg_rb_dsp_cfg_wire_t
	wire [7:0] dsp_cfg;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:107:1
	wire [7:0] rb_address;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:108:1
	wire [7:0] rb_data_write_to_reg;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:109:1
	wire [7:0] rb_data_read_from_reg;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:110:1
	wire rb_reg_en;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:111:1
	wire rb_write_en;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:112:1
	wire [1:0] rb_streamSt_mon;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:115:1
	wire [7:0] uart_address;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:116:1
	wire [7:0] uart_data_write_to_reg;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:117:1
	wire uart_reg_en;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:118:1
	wire uart_write_en;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:119:1
	wire [1:0] uart_streamSt_mon;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:124:1
	uart_if uart_inst(
		.clk(clk),
		.resetb(resetb),
		.uart_rx(uart_rx),
		.uart_tx(uart_tx),
		.address(uart_address),
		.data_write_to_reg(uart_data_write_to_reg),
		.data_read_from_reg(rb_data_read_from_reg),
		.reg_en(uart_reg_en),
		.write_en(uart_write_en),
		.streamSt_mon(uart_streamSt_mon)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:138:1
	assign rb_address = uart_address;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:139:1
	assign rb_data_write_to_reg = uart_data_write_to_reg;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:140:1
	assign rb_reg_en = uart_reg_en;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:141:1
	assign rb_write_en = uart_write_en;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:142:1
	assign rb_streamSt_mon = uart_streamSt_mon;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:147:1
	rb_fpga_template rb_fpga_template_inst(
		.clk(clk),
		.resetb(resetb),
		.address(rb_address),
		.data_write_in(rb_data_write_to_reg),
		.data_read_out(rb_data_read_from_reg),
		.reg_en(rb_reg_en),
		.write_en(rb_write_en),
		.sys_cfg(sys_cfg),
		.dsp_cfg(dsp_cfg)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:162:1
	pwm pwm_inst(
		.clock_in(clk),
		.reset(!resetb),
		.duty_cycle(sys_cfg[39-:8]),
		.pwm_out(pwm_out)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:169:1
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:170:1
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:172:1
	pll_126mhz_5x pll_inst(
		.clk_in(clk),
		.rst_n(resetb),
		.clk_5x(clk_serial),
		.pll_lock(hdmi_pll_locked)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:184:1
	wire tmds_clk_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:185:1
	wire tmds_d0_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:186:1
	wire tmds_d1_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:187:1
	wire tmds_d2_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:189:1
	hdmi_top hdmi_inst(
		.clk_pixel(clk_pixel),
		.clk_serial(clk_serial),
		.resetb(resetb),
		.tmds_clk_serial(tmds_clk_serial),
		.tmds_d0_serial(tmds_d0_serial),
		.tmds_d1_serial(tmds_d1_serial),
		.tmds_d2_serial(tmds_d2_serial),
		.clk_pixel_out(clk_test_out),
		.debug_video_active(hdmi_video_active),
		.debug_hsync(hdmi_hsync),
		.debug_vsync(hdmi_vsync),
		.debug_red(hdmi_red),
		.debug_green(hdmi_green),
		.debug_blue(hdmi_blue)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:214:1
	TLVDS_OBUF tmds_bufds_clk(
		.I(tmds_clk_serial),
		.O(tmds_clk_p),
		.OB(tmds_clk_n)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:220:1
	TLVDS_OBUF tmds_bufds_d0(
		.I(tmds_d0_serial),
		.O(tmds_d0_p),
		.OB(tmds_d0_n)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:226:1
	TLVDS_OBUF tmds_bufds_d1(
		.I(tmds_d1_serial),
		.O(tmds_d1_p),
		.OB(tmds_d1_n)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:232:1
	TLVDS_OBUF tmds_bufds_d2(
		.I(tmds_d2_serial),
		.O(tmds_d2_p),
		.OB(tmds_d2_n)
	);
endmodule
