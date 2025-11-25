`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Ruturajsinh Chauhan
// Module Name: fpga_translator
// Project Name: FPGA Address Translator for I2C Communication
// 
// Description: 
// FPGA Address Translator for enabling communication with multiple I2C slaves
// having identical physical addresses. Implements virtual addressing scheme
// where master uses different virtual addresses, and translator routes to
// correct slave by modifying address bits on-the-fly using XOR masking.
// 
// Problem Solved:
// When multiple I2C slaves have same physical address (e.g., both at 0x30),
// standard I2C cannot distinguish between them. This module allows master to
// use virtual addresses (e.g., 48 and 49) which are translated to physical
// address (48) with selective routing.
// 
// Features:
//   - Virtual to physical address translation via XOR masking
//   - Selective slave routing based on virtual address
//   - Bidirectional SDA multiplexing
//   - START/STOP condition detection
//   - Transparent to master - no protocol modifications needed
// 
// Address Translation:
//   Virtual Addr 48 → Slave 1 (Physical: 48, unmodified)
//   Virtual Addr 49 → Slave 2 (Physical: 48, bit-1 XORed)
// 
// Ports:
//   SDA       - Master I2C data line
//   SCL       - Master I2C clock line
//   SDA_out_1 - Slave 1 data line
//   SCL_out_1 - Slave 1 clock line
//   SDA_out_2 - Slave 2 data line
//   SCL_out_2 - Slave 2 clock line
//
//////////////////////////////////////////////////////////////////////////////////

module fpga_translator(
    inout SDA,
    inout SCL,
    inout SDA_out_1,
    inout SCL_out_1,
    inout SDA_out_2,
    inout SCL_out_2
);
   
    // Mask for address translation (bit-1 will be XORed)
    parameter [8:0] mask = 9'b000000010;
   
    // Internal registers
    reg [7:0] temp_address; // Stores captured address
    reg [3:0] bit_count; // Counts bits (0-7)
    reg [2:0] state; // FSM state
    reg select_slave; // 0=Slave2, 1=Slave1
    reg slave_en = 0; // Enable slave communication
    reg start = 0; // START condition flag
    reg stop = 0; // STOP condition flag
    reg drive_master = 1; // Bus control: 1=master, 0=slave
    reg [3:0] mask_counter = 8; // Tracks mask application
   
    // FSM state definitions
    localparam STATE_ADDR = 3'd0;
    localparam STATE_ADDRESS_ACK = 3'd1;
    localparam STATE_MASTER_SLAVE_DRIVE = 3'd2;
    localparam STATE_WAIT_ACK = 3'd3;
    localparam STATE_SLAVE_MASTER_ACK = 3'd4;
    
    // Clock distribution: Both slaves receive same SCL from master
    assign SCL_out_1 = SCL;
    assign SCL_out_2 = SCL;
   
    // SDA multiplexing: Controls bidirectional data flow
    // When drive_master=1: Master drives, pass to slaves
    // When drive_master=0: Selected slave drives back to master
    assign SDA = drive_master ? 1'bz :
                 (slave_en ? (select_slave ? SDA_out_1 : SDA_out_2) : 1'bz);
   
    // Slave 1 gets unmodified SDA
    assign SDA_out_1 = drive_master ? SDA : 1'bz;
   
    // Slave 2 gets XOR-masked SDA during address phase
    assign SDA_out_2 = drive_master ?
                       (state == STATE_ADDR ? SDA ^ mask[mask_counter] : SDA)
                       : 1'bz;
   
    // START condition detection: SDA falling edge when SCL is high
    always @(negedge SDA) begin
        if(start == 0 && SCL == 1) begin
            start <= 1;
            state <= STATE_ADDR;
            drive_master <= 1;
            bit_count <= 7;
            mask_counter <= 8;
        end
    end
   
    // Arm STOP detection on SCL rising edge
    always @(posedge SCL) begin
        if(stop == 0) stop <= 1;
    end
   
    // STOP condition detection: SDA rising edge when SCL is high
    always @(posedge SDA) begin
        if(stop == 1 && SCL == 1) begin
            stop <= 0;
            start <= 0;
            drive_master <= 1;
        end
    end
   
    // FSM state machine - posedge SCL: capture address and data
    always @(posedge SCL) begin
        if(start) begin
            case(state)
                STATE_ADDR: begin
                    temp_address[bit_count] <= SDA;
                   
                    if(bit_count == 0) begin
                        slave_en <= 1;
                       
                        // Decode and select slave
                        if(temp_address[7:1] == 7'd49)
                            select_slave <= 0;
                        else
                            select_slave <= 1;
                       
                        mask_counter <= 7;
                        state <= STATE_ADDRESS_ACK;
                        bit_count <= 7;
                    end else
                        bit_count <= bit_count - 1;
                end
               
                STATE_WAIT_ACK: begin
                    if(bit_count == 0) begin
                        state <= STATE_SLAVE_MASTER_ACK;
                        bit_count <= 7;
                    end else
                        bit_count <= bit_count - 1;
                end
            endcase
        end
    end
   
    // FSM output logic - negedge SCL: update control signals and bus direction
    always @(negedge SCL) begin
        if(start) begin
            case(state)
                STATE_ADDR: begin
                    mask_counter <= mask_counter - 1;
                end
               
                STATE_ADDRESS_ACK: begin
                    drive_master <= 0;
                    state <= STATE_MASTER_SLAVE_DRIVE;
                end
               
                STATE_MASTER_SLAVE_DRIVE: begin
                    if(temp_address[0])
                        drive_master <= 0;
                    else
                        drive_master <= 1;
                    state <= STATE_WAIT_ACK;
                end
               
                STATE_SLAVE_MASTER_ACK: begin
                    drive_master <= (temp_address[0]) ? 1'b1 : 1'b0;
                end
            endcase
        end
    end
    
endmodule