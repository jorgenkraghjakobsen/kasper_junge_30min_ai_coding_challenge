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
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:29:5
	input btn_s1_resetb;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:30:5
	input btn_s2;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:36:1
	// removed localparam type fpga_template_pkg_rb_sys_cfg_wire_t
	wire [50:0] sys_cfg;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:37:1
	// removed localparam type fpga_template_pkg_rb_dsp_cfg_wire_t
	wire [7:0] dsp_cfg;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:39:1
	assign debug_led = ~sys_cfg[37:32];
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:45:1
	wire hdmi_pll_locked;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:47:1
	wire resetb;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:49:5
	assign resetb = ~btn_s1_resetb;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:59:1
	wire [7:0] uart_address;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:60:1
	wire [7:0] uart_data_write_to_reg;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:61:1
	wire uart_reg_en;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:62:1
	wire uart_write_en;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:63:1
	wire [1:0] uart_streamSt_mon;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:68:1
	wire [7:0] uart_data_read_from_reg;
	uart_if uart_inst(
		.clk(clk),
		.resetb(resetb),
		.uart_rx(uart_rx),
		.uart_tx(uart_tx),
		.address(uart_address),
		.data_write_to_reg(uart_data_write_to_reg),
		.data_read_from_reg(uart_data_read_from_reg),
		.reg_en(uart_reg_en),
		.write_en(uart_write_en),
		.streamSt_mon(uart_streamSt_mon)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:85:1
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:87:1
	rb_fpga_template rb_fpga_template_inst(
		.clk(clk),
		.resetb(resetb),
		.address(uart_address),
		.data_write_in(uart_data_write_to_reg),
		.data_read_out(uart_data_read_from_reg),
		.reg_en(uart_reg_en),
		.write_en(uart_write_en),
		.sys_cfg(sys_cfg),
		.dsp_cfg(dsp_cfg)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:102:1
	pwm pwm_inst(
		.clock_in(clk),
		.reset(!resetb),
		.duty_cycle(sys_cfg[47-:8]),
		.pwm_out(pwm_out)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:113:1
	wire clk_pixel;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:114:1
	wire clk_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:116:1
	pll_126mhz_5x pll_inst(
		.clk_in(clk),
		.rst_n(resetb),
		.clk_5x(clk_serial),
		.pll_lock(hdmi_pll_locked)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:128:1
	wire tmds_clk_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:129:1
	wire tmds_d0_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:130:1
	wire tmds_d1_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:131:1
	wire tmds_d2_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:133:1
	hdmi_top hdmi_inst(
		.clk_serial(clk_serial),
		.resetb(resetb),
		.pattern_select(sys_cfg[31-:8]),
		.color_red_in(sys_cfg[23-:8]),
		.color_green_in(sys_cfg[15-:8]),
		.color_blue_in(sys_cfg[7-:8]),
		.tmds_clk_serial(tmds_clk_serial),
		.tmds_d0_serial(tmds_d0_serial),
		.tmds_d1_serial(tmds_d1_serial),
		.tmds_d2_serial(tmds_d2_serial)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:156:1
	TLVDS_OBUF tmds_bufds_clk(
		.I(tmds_clk_serial),
		.O(tmds_clk_p),
		.OB(tmds_clk_n)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:162:1
	TLVDS_OBUF tmds_bufds_d0(
		.I(tmds_d0_serial),
		.O(tmds_d0_p),
		.OB(tmds_d0_n)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:168:1
	TLVDS_OBUF tmds_bufds_d1(
		.I(tmds_d1_serial),
		.O(tmds_d1_p),
		.OB(tmds_d1_n)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:175:1
	TLVDS_OBUF tmds_bufds_d2(
		.I(tmds_d2_serial),
		.O(tmds_d2_p),
		.OB(tmds_d2_n)
	);
endmodule
