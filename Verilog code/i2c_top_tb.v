`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Ruturajsinh Chauhan
// 
// Create Date: 25.11.2025
// Module Name: i2c_top_tb
// Project Name: FPGA Address Translator for I2C
// Description: Testbench for I2C Top Module with Address Translator
// 
//////////////////////////////////////////////////////////////////////////////////

module i2c_top_tb();

    // Testbench signals
    reg clk;
    reg rst;
    reg [6:0] address;
    reg [7:0] data_in;
    reg read_write;
    reg en;
    wire [7:0] data_out;
    wire SDA;
    wire SCL;
    wire SDA_out_1;
    wire SCL_out_1;
    wire SDA_out_2;
    wire SCL_out_2;
    
    // Instantiate the Unit Under Test (UUT)
    i2c_top uut (
        .clk(clk),
        .rst(rst),
        .address(address),
        .data_in(data_in),
        .read_write(read_write),
        .en(en),
        .data_out(data_out),
        .SDA(SDA),
        .SCL(SCL),
        .SDA_out_1(SDA_out_1),
        .SCL_out_1(SCL_out_1),
        .SDA_out_2(SDA_out_2),
        .SCL_out_2(SCL_out_2)
    );
    
    // Clock generation - 100MHz (10ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
  
  	 // Test sequence — single write operation
    initial begin
      $dumpfile("i2c_top_tb.vcd");  // For waveform viewing
        $dumpvars(0, i2c_top_tb);

        // Reset and initialization
        rst = 1;
        en = 0;
        address = 7'd49;   // Slave address (same as in slave)
        data_in = 8'h0c;        // Data to write
        read_write = 0;                 // Write operation
        #50;
        rst = 0;
        #50;

        // Trigger a single I2C write
        en = 1;
        #54000;                  // Wait for transaction to complete
        read_write = 1; 

        // Wait a little before finishing
        #54500;
        $finish;
    end
  
  
    
   

endmodule
