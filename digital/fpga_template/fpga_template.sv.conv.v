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
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:33:1
	wire hdmi_pll_locked;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:35:1
	wire resetb;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:37:5
	assign resetb = ~btn_s1_resetb;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:46:1
	wire clk_pixel;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:47:1
	wire clk_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:49:1
	pll_126mhz_5x pll_inst(
		.clk_in(clk),
		.rst_n(resetb),
		.clk_5x(clk_serial),
		.pll_lock(hdmi_pll_locked)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:61:1
	wire tmds_clk_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:62:1
	wire tmds_d0_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:63:1
	wire tmds_d1_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:64:1
	wire tmds_d2_serial;
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:66:1
	hdmi_top hdmi_inst(
		.clk_serial(clk_serial),
		.resetb(resetb),
		.tmds_clk_serial(tmds_clk_serial),
		.tmds_d0_serial(tmds_d0_serial),
		.tmds_d1_serial(tmds_d1_serial),
		.tmds_d2_serial(tmds_d2_serial)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:82:1
	TLVDS_OBUF tmds_bufds_clk(
		.I(tmds_clk_serial),
		.O(tmds_clk_p),
		.OB(tmds_clk_n)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:88:1
	TLVDS_OBUF tmds_bufds_d0(
		.I(tmds_d0_serial),
		.O(tmds_d0_p),
		.OB(tmds_d0_n)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:94:1
	TLVDS_OBUF tmds_bufds_d1(
		.I(tmds_d1_serial),
		.O(tmds_d1_p),
		.OB(tmds_d1_n)
	);
	// Trace: /home/jakobsen/work/asic/workspace/kasper_junge_30min_ai_coding_challenge/digital/fpga_template/fpga_template.sv:101:1
	TLVDS_OBUF tmds_bufds_d2(
		.I(tmds_d2_serial),
		.O(tmds_d2_p),
		.OB(tmds_d2_n)
	);
endmodule
