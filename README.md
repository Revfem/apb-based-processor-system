# APB-Based Processor System

This repository contains an **APB-based processor system** implemented in SystemVerilog and Vivado.  

It includes:

- A simple processor (PROCESSOR_APB)
- Instruction memory (INSTR_MEM)
- Data memory (DATA_MEM_APB)
- APB peripherals:
  - MEAN calculator (MEAN_APB)
  - PWM generator (PWM_APB)
  - Button input interface (BTN_APB)
- Testbenches for each peripheral and the processor (e.g., `test_bench.sv`)

---

## Repository Structure

Currently all files are in the root as exported from Vivado.  

Key files:

- `DUT.sv` – top-level design instantiating processor, memory, and peripherals  
- `MEAN_APB.sv` – APB peripheral calculating the mean of 4 inputs  
- `PWM_APB.sv` – APB PWM generator  
- `BTN_APB.sv` – APB button input  
- `DATA_MEM_APB.sv` – APB-accessible data memory  
- `INSTR_MEM.sv` – instruction memory  
- `PROCESSOR_APB.sv` – processor core connecting APB master to memory and peripherals  
- `test_bench.sv` – testbench for the DUT

---

## How to Run Simulation

1. Open the project in **Vivado** or your simulator of choice.  
2. Compile all SystemVerilog files.  
3. Run `test_bench.sv` to simulate the processor and peripherals.  

Expected output (MEAN peripheral example):
MEAN result (should be 25)

```yaml

---

## Notes

- MEAN peripheral addresses start at **3072** in instruction memory.  
- Do not change Vivado-generated file names if you want to simulate immediately.  
- Keep the existing folder/files structure as exported by Vivado to avoid breaking the project.

---

## License

Specify your license here (MIT, GPL, etc.)


```
