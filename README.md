ErythrinaCore: A Dual-Issue Out-of-Order Machine
=======================

Contents at a glance:

* `playground/src/`: Chisel RTL designs.
* `emulator`: Simulation environment.

## Command

To generate Verilog:
```bash
make verilog
```

Build `build/emu` with either command.
```bash
make emu        # Standard build
make emu PGO=1  # Train Verilator with the bundled CoreMark image, then build the optimized emulator
```

To run the simulation:
```bash
make sim
```

To view the generated wavefile:
```bash
make wave
```

More details are on the way ...
