# APB-Based Processor System

This project is an **APB (Advanced Peripheral Bus) based processor system** implemented in SystemVerilog using Vivado.  
It includes a simple processor, instruction memory, data memory, and APB peripherals such as a **MEAN calculator**, **PWM generator**, and **button input** interface.

---

## Project Structure

CID2_proiect_Eva/
├── srcs/ # Vivado source files (SystemVerilog, constraints, IPs)
├── sim/ # Testbenches
├── README.md # This file
├──`srcs/` contains all the HDL source files exported from Vivado.
├──`sim/` contains testbenches for the DUT (Device Under Test).

---

## How to Simulate

1. Open the project in **Vivado** or your preferred simulator.
2. Compile the SystemVerilog sources in `srcs/`.
3. Run the testbench `test_bench.sv` located in `sim/`.
4. Observe results in the simulator console or waveform viewer.

**Example:** Running the MEAN peripheral test should output:
MEAN result (should be 25)
```yaml  
  ---

## Peripherals

- **MEAN_APB**: Calculates the mean of four 16-bit values using an APB interface.
- **PWM_APB**: Generates PWM signal based on limit values.
- **BTN_APB**: Reads 4-bit button input through APB.
- **DATA_MEM_APB**: Simple data memory accessible via APB.

---

## Notes

- Instruction memory addresses for the MEAN peripheral start at **3072**.
- Keep the Vivado source files in `srcs/` to avoid breaking the project structure.
- The project is set up to work with **Xilinx Vivado 2023.x**.

---

## License

Add your license here (MIT, GPL, etc.)

```





