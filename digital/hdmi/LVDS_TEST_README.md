# LVDS Clock Passthrough Test

Simple test design to verify differential clock output on Tang Nano 20K.

## Purpose

This test helps debug LVDS/differential output issues by:
1. Passing the 27MHz input clock directly to differential output pins
2. Providing a simple, minimal test case without complex logic
3. Allowing oscilloscope verification of differential signals

## What's Included

- **lvds_clock_test.v** - Minimal test module
  - Takes 27MHz clock input
  - Outputs clock on P pin and inverted clock on N pin (pseudo-differential)
  - Includes LED counter to verify clock is running

- **lvds_test.cst** - Constraint file for Tang Nano 20K
- **makefile_lvds_test** - Build script

## Pin Assignments (Tang Nano 20K)

| Signal | Pin | Function |
|--------|-----|----------|
| clk | 4 | 27 MHz input clock |
| btn_s1_resetb | 88 | Reset button (S1) |
| lvds_clk_test_p | 73 | Differential output positive (27 MHz) |
| lvds_clk_test_n | 74 | Differential output negative (inverted 27 MHz) |
| debug_led[5:0] | 15-20 | Debug LEDs (show running counter) |

**Note:** Pins 73/74 are normally used for I2C (SCL/SDA). This test temporarily uses them for differential clock output.

## Building and Loading

```bash
cd digital/hdmi

# Build the test
make -f makefile_lvds_test build

# Load to FPGA (temporary)
make -f makefile_lvds_test load

# Or flash to EPROM (persistent)
make -f makefile_lvds_test flash

# Clean build files
make -f makefile_lvds_test clean

# Show info
make -f makefile_lvds_test info
```

## Testing and Verification

### Visual Check
1. After loading, the debug LEDs should show a blinking pattern
2. This confirms the clock is running and the design is working

### Oscilloscope Measurement
1. Connect oscilloscope probe to pins 73 (P) and 74 (N)
2. Measure differential signal: P - N
3. Expected result: ~54 MHz square wave (27 MHz clock creates transitions on both edges)
4. P pin: 27 MHz clock signal
5. N pin: Inverted 27 MHz clock signal
6. Differential (P-N): Double amplitude, same frequency

### Expected Waveforms
```
Clk (27 MHz):     ‾‾‾‾|____|‾‾‾‾|____|‾‾‾‾
Pin 73 (P):       ‾‾‾‾|____|‾‾‾‾|____|‾‾‾‾
Pin 74 (N):       ____|‾‾‾‾|____|‾‾‾‾|____
Differential:     ‾‾‾‾‾‾‾‾‾____‾‾‾‾‾‾‾‾‾____  (2x amplitude)
```

## Implementation Notes

### Why Pseudo-Differential Instead of True LVDS?

This test uses pseudo-differential output (regular GPIO with inverted signal) instead of the ELVDS_OBUF primitive because:

1. **Open-source toolchain limitations**: The current open-source toolchain (Yosys + nextpnr-himbaechel + gowin_pack) has issues with ELVDS_OBUF primitives on LVDS-only pins
2. **Simpler for debugging**: Using regular GPIO pins is more flexible and easier to debug
3. **Still tests differential concept**: The pseudo-differential output verifies the basic differential signaling concept
4. **Accessible pins**: Uses edge connector pins that are easy to probe

### True LVDS vs Pseudo-Differential

| Feature | True LVDS (ELVDS_OBUF) | Pseudo-Differential (GPIO) |
|---------|------------------------|----------------------------|
| Voltage swing | ~350 mV | 3.3V |
| Common mode | ~1.25V | ~1.65V |
| Pin types | LVDS-only pins | Regular GPIO |
| Toolchain support | Limited in open-source | Full support |
| EMI/Noise | Lower | Higher |
| Good for | HDMI, high-speed data | Testing, prototyping |

## Next Steps for HDMI Debugging

If this test works (differential clock visible on oscilloscope):
1. ✅ Basic differential output works
2. Next: Try true ELVDS_OBUF with proprietary Gowin IDE tools
3. Check if HDMI pins (39/40, 37/38, 35/36, 33/34) are truly LVDS-only
4. Investigate if there's a special synthesis directive needed for ELVDS_OBUF in Yosys

If this test doesn't work:
1. Check hardware connections
2. Verify bitstream loaded correctly
3. Check debug LEDs for clock activity
4. Try different GPIO pins

## Troubleshooting

**No LED blinking:**
- Bitstream didn't load - try `make -f makefile_lvds_test load` again
- Reset button issue - press and release S1 button
- Clock not running - check power to board

**No differential signal on scope:**
- Wrong pins - verify probing pins 73/74
- Not using differential mode - set scope to measure (CH1 - CH2)
- Wrong ground - use board ground for scope ground

**Build fails:**
- Run `make -f makefile_lvds_test clean` first
- Check that all tools are installed (yosys, nextpnr-himbaechel, gowin_pack)
- Verify you're in the correct directory

## Files

- `digital/hdmi/lvds_clock_test.v` - Test module (Verilog)
- `digital/hdmi/lvds_test.cst` - Constraints file
- `digital/hdmi/makefile_lvds_test` - Build makefile
- `obj/lvds_clock_test/lvds_clock_test.fs` - Generated bitstream (after build)

## Design Details

### Clock Domain
- Single clock domain: 27 MHz input clock
- All logic runs on this clock
- No PLLs, no clock dividers (keeps it simple)

### Reset Logic
- Active-high reset (internal)
- Button S1 pulls HIGH when pressed on Tang Nano 20K
- Reset signal is inverted internally to get active-high reset

### LED Counter
- 26-bit counter increments every clock cycle
- Top 6 bits displayed on LEDs (active LOW)
- LEDs blink at ~0.4 Hz (27 MHz / 2^26 ≈ 0.4 Hz)
- Inverted for active-LOW LEDs on Tang Nano 20K

### Differential Output
- P output = clock signal (pin 73)
- N output = inverted clock (pin 74)
- Creates complementary differential pair
- Both pins configured with DRIVE=16 for strong output

## Success Criteria

✅ Test is successful if:
1. Build completes without errors
2. Bitstream loads to FPGA
3. Debug LEDs show blinking pattern (confirming clock is running)
4. Oscilloscope shows 27 MHz differential signal on pins 73/74
5. P and N signals are inverted copies of each other
