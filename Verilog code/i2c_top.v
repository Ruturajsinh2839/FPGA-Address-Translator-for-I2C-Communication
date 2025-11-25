`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.11.2025 21:15:56
// Design Name: 
// Module Name: i2c_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


//////////////////////////////////////////////////////////////////////////////////
// Engineer: Ruturajsinh Chauhan
// Module Name: i2c_top
// Project Name: FPGA Address Translator for I2C Communication
// 
// Description: 
// Top-level module integrating I2C master, address translator, and two slaves.
// Demonstrates complete system for communicating with multiple I2C slaves
// having identical physical addresses using virtual addressing scheme.
// 
// System Architecture:
//   Master → Translator → Slave 1 (Physical Addr: 48)
//                      → Slave 2 (Physical Addr: 48)
// 
// Master uses virtual addresses:
//   Virtual 48 → routed to Slave 1
//   Virtual 49 → routed to Slave 2 (translated to physical 48)
// 
// Instantiated Modules:
//   - i2c_master: Initiates I2C transactions
//   - fpga_translator: Routes and translates addresses
//   - i2c_slave (x2): Two slaves with same physical address
//
//////////////////////////////////////////////////////////////////////////////////

module i2c_top(
    input clk,    // system clk
    input rst,    // reset 
    input [6:0] address, // slave address
    input [7:0] data_in, // data input
    input read_write, // read_write
    input en ,  // enable master
    output [7:0] data_out, // data output 
    inout SDA, //serial clock line
    inout SCL ,//Serial data line
    inout SDA_out_1,
    inout SCL_out_1,
    inout SDA_out_2,
    inout SCL_out_2
    );
    
    wire [7:0] data_o;
    assign data_out = data_o;
    
    // Instantiate I2C Master
    i2c_master master(clk,rst,address,data_in,read_write,en,data_o,SCL,SDA);
    
    // Instantiate FPGA Address Translator
    fpga_translator tarn(SDA,SCL,SDA_out_1,SCL_out_1,SDA_out_2,SCL_out_2);
    
    // Instantiate I2C Slave 1 (Physical Address: 48)
    i2c_slave  slave1(SCL_out_1,SDA_out_1);
    
    // Instantiate I2C Slave 2 (Physical Address: 48 - same as Slave 1)
    i2c_slave  slave2(SCL_out_2,SDA_out_2);
    
endmodule
