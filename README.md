# FPGA Address Translator for I2C Communication

A complete I2C (Inter-Integrated Circuit) protocol implementation in Verilog with master-slave architecture and FPGA-based address translation for multiple slaves with identical physical addresses.

## 📋 Overview

This project implements an innovative FPGA Address Translator that enables communication with multiple I2C slave devices having the same physical address. The design supports standard I2C protocol with 7-bit slave addressing and 8-bit data transmission, operating at configurable clock speeds (400kHz/800kHz).

### The Problem
In I2C systems, each slave must have a unique address. However, when using multiple identical devices (e.g., sensors, EEPROMs), they often share the same hardcoded address, making direct communication impossible.

### The Solution
This FPGA translator introduces **virtual addressing**: the master sends virtual addresses (48 and 49), and the translator routes communication to the correct physical slave (both at address 48) using XOR masking and intelligent slave selection.

## 🔑 Key Features

- **Virtual Addressing**: Enables communication with multiple slaves having identical physical addresses
- **XOR Address Masking**: Transparent address translation using bit manipulation
- **7-bit Slave Addressing**: Standard I2C addressing format
- **8-bit Data Transfer**: Send and receive 8-bit data packets
- **Configurable Clock Speed**: Supports 400kHz and 800kHz I2C clock frequencies
- **Multi-Slave Support**: Communicates with multiple I2C slave devices simultaneously
- **Bidirectional Communication**: Full support for read and write operations
- **Acknowledgment Handling**: Complete ACK/NACK implementation

## 🌐 Online Simulation

Try the design online: [EDA Playground Simulation](https://www.edaplayground.com/x/8RcR)

## 📁 Project Structure

```
Vichark/
├── Verilog code/
│   ├── i2c_top.v          # Top-level module integrating all components
│   ├── i2c_master.v       # I2C master controller with FSM
│   ├── i2c_slave.v        # I2C slave device implementation
│   ├── fpga_translator.v  # Address translator for slave routing
│   ├── clk_divider.v      # Clock divider for I2C timing
│   └── i2c_top_tb.v       # Testbench for system verification
├── Output/                # FSM diagrams and simulation waveforms
│   ├── System_Architecture.png
│   ├── Fpga_translator_fsm.png
│   ├── ADDRESS 48.png
│   ├── ADDRESS 49.png
│   ├── slave_address_48.png
│   └── slave_address_49.png
├── Files/
│   └── Report.pdf         # Complete project documentation
├── DOCUMENTATION.md       # Detailed design documentation
├── I2C_Documentation_Overleaf.tex  # LaTeX source
└── README.md
```

## 🏗️ Architecture

The system consists of five main modules:

### 1. **i2c_top** (Top-Level Integration)
Integrates all components and manages the overall system connectivity. Connects one I2C master with multiple slaves through an address translator.

### 2. **i2c_master** (Master Controller)
Controls I2C transactions with a finite state machine implementing the complete I2C protocol.

### 3. **i2c_slave** (Slave Device)
Responds to master requests, handles read/write operations, and maintains internal memory.

### 4. **fpga_translator** (Address Translator)
Routes communication between master and appropriate slave based on address translation logic using XOR masking.

### 5. **clk_divider** (Clock Generator)
Generates the I2C clock signal (SCL) from the system clock.

### System Architecture Diagram

![System Architecture](Output/System_Architecture.png)

The architecture shows how the master communicates with two slaves (both at physical address 48) through the FPGA translator using virtual addresses 48 and 49.

## 🔌 Module Interfaces

### i2c_top
```verilog
Inputs:
  - clk          : System clock (100MHz)
  - rst          : Active high reset
  - address[6:0] : 7-bit slave address
  - data_in[7:0] : 8-bit data to transmit
  - read_write   : Operation select (1=read, 0=write)
  - en           : Enable master transaction

Outputs:
  - data_out[7:0]: 8-bit received data

Bidirectional:
  - SDA, SCL     : I2C bus lines (master)
  - SDA_out_1/2  : I2C data lines (slaves)
  - SCL_out_1/2  : I2C clock lines (slaves)
```

## 📊 Simulation Results

### FPGA Translator FSM
![Translator FSM](Output/Fpga_translator_fsm.png)

The translator implements a 5-state Mealy machine for address translation and slave routing.

### Virtual Address 48 (Slave 1)
![Address 48 Write](Output/ADDRESS%2048.png)

Waveform showing write operation to virtual address 48, routed to Slave 1.

### Virtual Address 49 (Slave 2)
![Address 49 Write](Output/ADDRESS%2049.png)

Waveform showing write operation to virtual address 49, routed to Slave 2.

### Slave Response - Address 48
![Slave 48 Response](Output/slave_address_48.png)

### Slave Response - Address 49
![Slave 49 Response](Output/slave_address_49.png)

## 🚀 Getting Started

### Prerequisites
- Xilinx Vivado (or compatible FPGA tools)
- Verilog simulator (ModelSim/Vivado Simulator)
- FPGA development board (for hardware implementation)

### Quick Start - Online Simulation
Visit [EDA Playground](https://www.edaplayground.com/x/8RcR) to run the simulation directly in your browser without any installation.

### Simulation (Local)
1. Add all Verilog files to your project
2. Set `i2c_top_tb.v` as the testbench
3. Run simulation and verify waveforms
4. Check VCD output for detailed timing analysis

### Synthesis
1. Open Xilinx Vivado
2. Create new project and add all `.v` files
3. Set `i2c_top` as top module
4. Configure constraints (timing, pin assignments)
5. Run synthesis and implementation
6. Generate bitstream for FPGA programming

## ⚙️ Configuration

### Clock Speed Adjustment
Modify the `MAX_CLK_COUNT` parameter in `i2c_master.v`:
```verilog
// For 400kHz: MAX_CLK_COUNT = 125 (with 100MHz system clock)
// For 800kHz: MAX_CLK_COUNT = 62
clk_divider #(.MAX_CLK_COUNT(125)) clk_div(.clk(clk),.rst(rst),.tick(tick));
```

### Slave Address Configuration
Set slave addresses in `i2c_slave.v`:
```verilog
i2c_slave #(.address(7'd48)) slave1(SCL_out_1, SDA_out_1);
```

## 📊 Timing Specifications

- **System Clock**: 100MHz
- **I2C Clock (SCL)**: 400kHz (default) or 800kHz
- **I2C Period**: 2.5μs @ 400kHz
- **Setup/Hold Times**: Compliant with I2C specification

## 🎯 Use Cases

- FPGA-based sensor interfacing
- Multi-device I2C communication
- Embedded system prototyping
- I2C protocol learning and testing
- Address routing and translation applications

## 📝 Design Details

For detailed architecture, FSM diagrams, and design challenges, refer to:
- **[DOCUMENTATION.md](DOCUMENTATION.md)** - Comprehensive design documentation
- **[Report.pdf](Files/Report.pdf)** - Complete project report with theoretical background, implementation details, simulation results, and analysis

### Address Translation Mechanism
- **Virtual Address 48** → Physical Address 48 → **Slave 1**
- **Virtual Address 49** → Physical Address 48 → **Slave 2**
- Uses XOR mask `9'b000000010` on bit-1 for transparent translation
- Slave selection based on address bit[0]: 0→Slave1, 1→Slave2

## 🎯 Applications

- FPGA-based sensor interfacing with identical sensors
- Multi-device I2C communication systems
- Embedded system prototyping
- I2C protocol learning and testing
- Address routing and translation applications
- Systems requiring multiple identical I2C devices

## 🤝 Contributing

Feel free to fork this repository and submit pull requests for improvements or bug fixes.

## 📄 License

This project is open-source and available for educational and commercial use.

## 👤 Author

**Ruturajsinh Chauhan**

## 📧 Contact

For questions or suggestions, please open an issue in the repository.

---

**Note**: This design solves the real-world problem of using multiple I2C devices with identical addresses by implementing a virtual addressing scheme through FPGA-based address translation.
