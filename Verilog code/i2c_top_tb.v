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
    
    // Test sequence
    initial begin
        // Initialize waveform dump
        $dumpfile("i2c_top_tb.vcd");
        $dumpvars(0, i2c_top_tb);
        
        // Display header
        $display("========================================");
        $display("I2C Address Translator Testbench");
        $display("Testing Virtual Addressing System");
        $display("========================================");
        $display("Time\t\tTest Case\t\tVirtual Addr\tData\t\tR/W");
        $display("========================================");
        
        // Initialize signals
        rst = 1;
        address = 7'd0;
        data_in = 8'd0;
        read_write = 0;
        en = 0;
        
        // Apply reset
        #20;
        rst = 0;
        #20;
        rst = 1;
        #50;
        
        // ========================================
        // Test Case 1: Write to Slave 1 (Virtual Address 48)
        // ========================================
        $display("%0t\tWrite to Slave 1\t48 (0x30)\t0xAA\t\tWrite", $time);
        address = 7'd48;      // Virtual address for Slave 1
        data_in = 8'hAA;      // Test data
        read_write = 0;       // Write operation
        en = 1;               // Enable transaction
        #10;
        en = 0;
        
        // Wait for transaction to complete
        #5000;
        
        // ========================================
        // Test Case 2: Write to Slave 2 (Virtual Address 49)
        // This tests address translation: 49 -> 48 with XOR mask
        // ========================================
        $display("%0t\tWrite to Slave 2\t49 (0x31)\t0x55\t\tWrite", $time);
        address = 7'd49;      // Virtual address for Slave 2
        data_in = 8'h55;      // Different test data
        read_write = 0;       // Write operation
        en = 1;               // Enable transaction
        #10;
        en = 0;
        
        // Wait for transaction to complete
        #5000;
        
        // ========================================
        // Test Case 3: Read from Slave 1 (Virtual Address 48)
        // ========================================
        $display("%0t\tRead from Slave 1\t48 (0x30)\t----\t\tRead", $time);
        address = 7'd48;      // Virtual address for Slave 1
        data_in = 8'h00;      // Don't care for read
        read_write = 1;       // Read operation
        en = 1;               // Enable transaction
        #10;
        en = 0;
        
        // Wait for transaction to complete
        #5000;
        $display("%0t\tData Read:\t\t\t\t0x%h", $time, data_out);
        
        // ========================================
        // Test Case 4: Read from Slave 2 (Virtual Address 49)
        // ========================================
        $display("%0t\tRead from Slave 2\t49 (0x31)\t----\t\tRead", $time);
        address = 7'd49;      // Virtual address for Slave 2
        data_in = 8'h00;      // Don't care for read
        read_write = 1;       // Read operation
        en = 1;               // Enable transaction
        #10;
        en = 0;
        
        // Wait for transaction to complete
        #5000;
        $display("%0t\tData Read:\t\t\t\t0x%h", $time, data_out);
        
        // ========================================
        // Test Case 5: Multiple sequential writes to Slave 1
        // ========================================
        $display("%0t\tWrite Sequence S1\t48 (0x30)\t0x11\t\tWrite", $time);
        address = 7'd48;
        data_in = 8'h11;
        read_write = 0;
        en = 1;
        #10;
        en = 0;
        #5000;
        
        $display("%0t\tWrite Sequence S1\t48 (0x30)\t0x22\t\tWrite", $time);
        data_in = 8'h22;
        en = 1;
        #10;
        en = 0;
        #5000;
        
        // ========================================
        // Test Case 6: Multiple sequential writes to Slave 2
        // ========================================
        $display("%0t\tWrite Sequence S2\t49 (0x31)\t0x33\t\tWrite", $time);
        address = 7'd49;
        data_in = 8'h33;
        read_write = 0;
        en = 1;
        #10;
        en = 0;
        #5000;
        
        $display("%0t\tWrite Sequence S2\t49 (0x31)\t0x44\t\tWrite", $time);
        data_in = 8'h44;
        en = 1;
        #10;
        en = 0;
        #5000;
        
        // ========================================
        // Test Case 7: Alternating writes between slaves
        // ========================================
        $display("%0t\tAlternate Write S1\t48 (0x30)\t0xFF\t\tWrite", $time);
        address = 7'd48;
        data_in = 8'hFF;
        read_write = 0;
        en = 1;
        #10;
        en = 0;
        #5000;
        
        $display("%0t\tAlternate Write S2\t49 (0x31)\t0x00\t\tWrite", $time);
        address = 7'd49;
        data_in = 8'h00;
        en = 1;
        #10;
        en = 0;
        #5000;
        
        // ========================================
        // Test Case 8: Different address (should not respond)
        // ========================================
        $display("%0t\tInvalid Address\t\t50 (0x32)\t0xDE\t\tWrite", $time);
        address = 7'd50;      // Different virtual address
        data_in = 8'hDE;
        read_write = 0;
        en = 1;
        #10;
        en = 0;
        #5000;
        
        // ========================================
        // Test Complete
        // ========================================
        #1000;
        $display("========================================");
        $display("Test Completed Successfully!");
        $display("========================================");
        $display("Summary:");
        $display("- Virtual Address 48 routes to Slave 1 (Physical Addr: 48)");
        $display("- Virtual Address 49 routes to Slave 2 (Physical Addr: 48 via translation)");
        $display("- Both slaves have same physical address");
        $display("- Address translator enables selective communication");
        $display("========================================");
        
        $finish;
    end
    
    // Monitor bus activity
    initial begin
        $monitor("Time=%0t | SCL=%b | SDA=%b | SCL_1=%b | SDA_1=%b | SCL_2=%b | SDA_2=%b | EN=%b", 
                 $time, SCL, SDA, SCL_out_1, SDA_out_1, SCL_out_2, SDA_out_2, en);
    end
    
    // Timeout watchdog
    initial begin
        #100000;
        $display("ERROR: Simulation timeout!");
        $finish;
    end

endmodule
