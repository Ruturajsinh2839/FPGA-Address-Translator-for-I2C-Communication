`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Ruturajsinh Chauhan
// Create Date: 24.11.2025 18:57:52
// Module Name: clk_divider
// Project Name: FPGA Address Translator for I2C Communication
// 
// Description: 
// Clock divider module that generates timing ticks for I2C clock generation.
// Divides the system clock (100MHz) to create precise timing for I2C protocol.
// Default configuration: 400kHz I2C clock (MAX_CLK_COUNT = 125)
// 
// Parameters:
//   MAX_CLK_COUNT - Number of system clock cycles per tick (default: 125)
//                   For 400kHz: 100MHz / (2 * 400kHz) = 125
//                   For 800kHz: 100MHz / (2 * 800kHz) = 62.5 ≈ 63
// 
// Ports:
//   clk  - System clock input (100MHz)
//   rst  - Active high reset signal
//   tick - Output pulse generated when counter reaches MAX_CLK_COUNT
//
//////////////////////////////////////////////////////////////////////////////////


module clk_divider #(parameter MAX_CLK_COUNT = 125 )(
    input clk,
    input rst,
    output tick
    );
    
    // Calculate counter width based on MAX_CLK_COUNT
    localparam WIDTH = (MAX_CLK_COUNT==1)? 1:$clog2(MAX_CLK_COUNT);
    
    reg [WIDTH-1:0] count = 0;
    
    // Counter logic: Increment until MAX_CLK_COUNT, then reset
    always @( posedge clk or posedge rst) begin
        if(tick||rst == 1'b1) begin
        count <=0;
        end else begin
        count <= count +1;
        end
    end    
    
    // Generate tick pulse when counter reaches maximum   
    assign tick = (count == MAX_CLK_COUNT) ? 1'b1: 1'b0;
    
endmodule
