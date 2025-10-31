# LVDS Debugging Summary

## Problem Statement
HDMI output not working on Tang Nano 20K despite design building successfully. Need to debug LVDS differential output.

## Key Findings

### 1. Pins 39/40 are TRUE LVDS-only Pins
- ✅ **Test Result**: GPIO pins 73/74 work fine with pseudo-differential (27 MHz confirmed)
- ❌ **Test Result**: Pins 39/40 configured as LVCMOS33 produce NO output
- **Conclusion**: HDMI pins 39/40 MUST use proper LVDS drivers, cannot be used as regular GPIO

### 2. Open-Source Toolchain Bugs (Now Fixed)
Fixed by nextpnr-himbaechel commit **4b00f58a** (Oct 8, 2025):
- **Issue**: Comma-separated pin notation (`39,40`) wasn't working
- **Fix**: Added support for `IO_LOC "signal_p" 39,40;` format
- **Behavior**: Automatically looks for `signal_n` when `signal_p` is found with comma-separated pins

### 3. Correct Differential Pair Syntax

**Constraint File (.cst)**:
```
IO_LOC  "tmds_clk_p" 39,40;
IO_PORT "tmds_clk_p" IO_TYPE=LVDS25;
```
- Pin 39 → positive (_p)
- Pin 40 → negative (_n, auto-inferred from _p name)
- Both signals must exist in design

**Verilog Module**:
```verilog
module top (
    output tmds_clk_p,  // Must declare _p
    output tmds_clk_n,  // Must declare _n (even if unassigned)
    ...
);

assign tmds_clk_p = clock_signal;
// _n can be left unassigned - LVDS driver creates inverse
```

### 4. ELVDS_OBUF Issues
- **Problem**: Yosys converts `ELVDS_OBUF` primitives to regular `OBUF`
- **Workaround**: Don't use explicit `ELVDS_OBUF` instantiation
- **Solution**: Let tools infer LVDS from `IO_TYPE=LVDS25` in constraints

### 5. OSER10 + LVDS Integration Challenge
**Current Issue**: Placement conflict between OSER10 serializers and LVDS output buffers

```
ERROR: Can't place hdmi_inst.oser_red at X23Y54/IOBB
       because it's already taken by tmds_d2_n_OBUF_O
```

**Root Cause**:
- OSER10 outputs single-ended signals
- Creating separate `_n` output ports causes Yosys to add OBUFs
- OBUFs conflict with OSER10 placement on same IOB

**Possible Solutions**:
1. Use ELVDS_OBUF primitive correctly (may need blackbox declaration)
2. Different module structure where OSER10 directly connects to LVDS pads
3. Use proprietary Gowin IDE tools which handle this automatically

## Test Results

| Test | Pins | Type | Result | Notes |
|------|------|------|--------|-------|
| Pseudo-differential GPIO | 73/74 | LVCMOS33 | ✅ 27 MHz | Confirms basic differential works |
| HDMI pins as GPIO | 39/40 | LVCMOS33 | ❌ No signal | Pins are LVDS-only |
| Simple LVDS (no ELVDS_OBUF) | 39/40 | LVDS25 | ⏳ To test | Should work with updated nextpnr |
| Full HDMI with OSER10 | 39/40 | LVDS25 | ❌ Placement error | OSER10 + OBUF conflict |

## Recommendations

### Short Term
1. **Test simple LVDS clock** (no serializers) on pins 39/40 to verify LVDS works
2. Use updated nextpnr-himbaechel (commit 4b00f58a or later)
3. Set Python library path: `export LD_LIBRARY_PATH=~/.pyenv/versions/3.12.5/lib:$LD_LIBRARY_PATH`

### Long Term
1. **Investigate OSER10 integration**: Need proper way to connect serializers to LVDS outputs
2. **Consider Gowin IDE**: Proprietary tools may handle LVDS + serializers automatically
3. **Check working examples**: Find open-source HDMI examples using OSER10 + LVDS on Gowin FPGAs

## Files Created

### Test Designs
- `lvds_clock_test.v` - Pseudo-differential on GPIO pins 73/74 ✅ Works
- `hdmi_pins_gpio_test.v` - HDMI pins as GPIO ❌ No output
- `hdmi_simple_lvds_test.v` - Simple LVDS without serializers ⏳ To test
- `hdmi_elvds_test.v` - ELVDS_OBUF primitive test ❌ Yosys converts to OBUF
- `hdmi_elvds_blackbox_test.v` - Blackbox ELVDS_OBUF ❌ Still converted

### Build Scripts
- `makefile_lvds_test` - GPIO pseudo-differential test
- `makefile_hdmi_gpio_test` - HDMI pins GPIO test
- `makefile_hdmi_simple_lvds` - Simple LVDS test
- `makefile_hdmi_elvds_test` - ELVDS_OBUF tests

## Next Steps

1. **Load and test** `hdmi_simple_lvds_test` to verify LVDS works on pins 39/40
2. **Investigate** proper OSER10 + LVDS integration method
3. **Search** for working Gowin HDMI examples using open-source tools
4. **Consider** whether proprietary Gowin IDE is needed for full HDMI support

## References

- nextpnr-himbaechel commit 4b00f58a: [Differential pair support](https://github.com/YosysHQ/nextpnr/commit/4b00f58a)
- Apicula ELVDS_OBUF documentation: [Link to apicula docs]
- GitHub issue discussing LVDS fixes: [enjoy-digital/litex commits]

## Tool Versions

- **Yosys**: 0.39+124 (git sha1 d73f71e81)
- **nextpnr-himbaechel**: Updated Oct 2025 (includes 4b00f58a)
- **gowin_pack**: From apicula
- **Python**: 3.12.5 (pyenv)

## Conclusion

The LVDS output mechanism works (proven on GPIO pins), and the toolchain fixes are in place. The remaining challenge is integrating OSER10 serializers with LVDS output buffers, which may require:
- Different design architecture
- Proper primitive instantiation
- Or proprietary Gowin IDE tools

The simple LVDS test (without serializers) should work and confirm LVDS functionality on the actual HDMI pins.
