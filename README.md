# FPGA Address Translator for I2C Communication

An FPGA-based I2C address translator that enables communication with multiple slave devices having identical physical addresses using virtual addressing.

## 📋 Overview

This project solves the problem of using multiple I2C devices with the same hardcoded address. The FPGA translator uses **virtual addressing** - the master sends virtual addresses (48 and 49), and the translator routes communication to the correct physical slave (both at address 48) using XOR masking.

## 🔑 Key Features

- Virtual addressing for multiple slaves with identical physical addresses
- XOR address masking for transparent translation
- Standard I2C protocol (7-bit addressing, 8-bit data)
- Configurable clock speed (400kHz/800kHz)
- Full read/write operations with ACK/NACK handling

**🌐 Try Online:** [EDA Playground Simulation](https://www.edaplayground.com/x/8RcR)

## 📁 Project Structure

```
Vichark/
├── Verilog code/          # All HDL modules
│   ├── i2c_top.v          # Top-level integration
│   ├── i2c_master.v       # Master controller
│   ├── i2c_slave.v        # Slave device
│   ├── fpga_translator.v  # Address translator
│   └── clk_divider.v      # Clock generator
├── Output/                # Diagrams and waveforms
├── Files/Report.pdf       # Complete documentation
└── README.md
```

## 🏗️ Architecture

![System Architecture](Output/System_Architecture.png)

**5 Main Modules:**
- **i2c_top** - Top-level integration
- **i2c_master** - Master controller with FSM
- **i2c_slave** - Slave device implementation
- **fpga_translator** - Address translator (XOR masking)
- **clk_divider** - Clock generator

## 📊 Results

### FPGA Translator FSM
![Translator FSM](Output/Fpga_translator_fsm.png)

### Simulation Waveforms
![Virtual Address 48](Output/ADDRESS%2048.png)
![Virtual Address 49](Output/ADDRESS%2049.png)

## 🚀 Getting Started

**Online:** [EDA Playground](https://www.edaplayground.com/x/8RcR) - Run simulation in your browser

**Local Simulation:**
1. Add all `.v` files to your simulator
2. Run `i2c_top_tb.v` testbench
3. View waveforms and verify operation

## ⚙️ Configuration

**Clock Speed:** Modify `MAX_CLK_COUNT` in `i2c_master.v` (125 for 400kHz, 62 for 800kHz)  
**Address Translation:** Virtual 48→Slave1, Virtual 49→Slave2 (both physical address 48)

## 📝 Documentation

Complete project report: **[Report.pdf](Files/Report.pdf)**

## 👤 Author

**Ruturajsinh Chauhan**

---

*Solving the challenge of multiple I2C devices with identical addresses through FPGA-based virtual addressing.*
