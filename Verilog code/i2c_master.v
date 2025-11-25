`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Ruturajsinh Chauhan
// Module Name: i2c_master
// Project Name: FPGA Address Translator for I2C Communication
// 
// Description: 
// I2C Master controller implementing complete I2C protocol with FSM.
// Supports both read and write operations with 7-bit slave addressing.
// Generates START, STOP conditions and handles ACK/NACK responses.
// Operates at configurable speeds (400kHz/800kHz).
// 
// Features:
//   - 7-bit slave addressing + 1 R/W bit = 8-bit address frame
//   - 8-bit data transmission and reception
//   - Automatic START and STOP condition generation
//   - ACK/NACK detection and generation
//   - Bidirectional SDA control
// 
// Ports:
//   clk        - System clock (100MHz)
//   rst        - Active high reset
//   address    - 7-bit slave address
//   data_in    - 8-bit data to write
//   read_write - Operation: 1=Read, 0=Write
//   en         - Enable signal to start transaction
//   data_out   - 8-bit data read from slave
//   SCL        - I2C clock line (bidirectional)
//   SDA        - I2C data line (bidirectional)
//
//////////////////////////////////////////////////////////////////////////////////

module i2c_master(
    input clk,    // system clk
    input rst,    // reset 
    input [6:0] address, // slave address
    input [7:0] data_in, // data input
    input read_write, // read_write
    input en ,  // enable master
    output reg [7:0] data_out, // data output 
    inout SCL, //serial clock line
    inout SDA //Serial data line
);

   wire tick;
   reg i2c_clk;
   reg i2c_sda;
   reg [3:0] bit_count;
   reg [7:0] temp_address;
   reg [7:0] temp_data_in;
   reg [2:0] state;
   reg wr_en;
   reg i2c_clk_en;
   
   // FSM state definitions
   localparam STATE_IDLE =3'd0;
   localparam STATE_START =3'd1;
   localparam STATE_SEND_ADDR =3'd2;
   localparam STATE_RECEIVE_ACK =3'd3;
   localparam STATE_READ_DATA =3'd4;
   localparam STATE_SEND_DATA =3'd5;
   localparam STATE_SEND_RECEIVE_ACK =3'd6;
   localparam STATE_STOP =3'd7;
   
   // Clock divider for I2C timing
   // I2C clock speed = 400kHz or 800kHz
   // MAX_CLK_COUNT = System_Clock / (2 * I2C_Clock)
   // For 400kHz: 100MHz / (2 * 400kHz) = 125
   // Each edge (posedge/negedge) = 1.25μs, full period = 2.5μs
   clk_divider #(.MAX_CLK_COUNT(125)) clk_div(.clk(clk),.rst(rst),.tick(tick));
   
   // Generate I2C clock by toggling on tick
   always @(posedge tick or posedge rst) begin
        if(rst) i2c_clk <=0;
        else i2c_clk <= ~i2c_clk;
   end
   
   // SCL output: enabled during transaction, held high otherwise
   assign SCL = i2c_clk_en ? i2c_clk : 1'b1;
   
   // SDA output: master drives when wr_en=1, high-Z otherwise
   assign SDA = (wr_en) ? i2c_sda : 1'bz;
   
   // I2C clock enable logic: disabled during IDLE, START, and STOP states
   always @(negedge i2c_clk or posedge rst) begin
       if(rst==1) i2c_clk_en <= 1'b0;
       else if (state == STATE_IDLE || state == STATE_START || state == STATE_STOP)
       i2c_clk_en <= 1'b0;
       else i2c_clk_en <= 1'b1;
   end
   
   // FSM state machine - posedge i2c_clk: sample data and update state
   always @(posedge i2c_clk or posedge rst ) begin
           if(rst ==1) begin
           temp_address <= 8'd0;
           state <= STATE_IDLE;
           temp_data_in <= 8'd0;
           bit_count <= 0;
           wr_en <= 1;
           end else begin
                case(state) 
                      
                      STATE_IDLE: begin
                            
                            if(en) begin
                            state <= STATE_START;
                            temp_address <= {address,read_write};
                            temp_data_in <= data_in;
                            end
                      
                      
                      end
                      
                      STATE_START: begin
                          state <= STATE_SEND_ADDR;
                          bit_count <= 7;
                      end
                      
                      STATE_SEND_ADDR: begin
                          if(bit_count ==0) begin
                          state <=STATE_RECEIVE_ACK;
                          end
                          else  
                          bit_count <= bit_count -1;
                      end
                      
                      STATE_RECEIVE_ACK: begin
                            bit_count <= 7;
                            if(!SDA) state <= (read_write)? STATE_READ_DATA : STATE_SEND_DATA;
                            else state <= STATE_STOP;
                      end
                      
                      STATE_READ_DATA: begin
                            data_out[bit_count] <= SDA;
                            
                            if(bit_count == 0) begin
                             state <= STATE_SEND_RECEIVE_ACK;
                             bit_count <= 7;
                             end 
                            else bit_count <= bit_count -1;
                       
                      end
                      
                      STATE_SEND_DATA: begin
                            
                            if(bit_count == 0) begin
                             state <= STATE_SEND_RECEIVE_ACK;
                             bit_count <= 7;
                             end 
                            else bit_count <= bit_count -1;
                      
                      end
                      
                      STATE_SEND_RECEIVE_ACK: begin
                            state <= STATE_STOP;
                      end
                      
                      STATE_STOP: begin
                           state <= STATE_IDLE; 
                      end
                     
                endcase 
           end     
   end
   
   // FSM output logic - negedge i2c_clk: update SDA and control signals
   always @(negedge i2c_clk or posedge rst ) begin
           if(rst ==1) begin
           wr_en <= 1;
           i2c_sda <= 1;
           end else begin
                case(state) 
                      
                      STATE_IDLE: begin
                        wr_en <= 1;
                        i2c_sda <= 1;
                      end
                      
                      STATE_START: begin
                        wr_en <= 1;
                        i2c_sda <= 0;
                      end
                      
                      STATE_SEND_ADDR: begin
                        wr_en <= 1;
                        i2c_sda <= temp_address[bit_count];
                      end
                      
                      STATE_RECEIVE_ACK: begin
                          wr_en <= 0;
                      end
                      
                      STATE_READ_DATA: begin
                          wr_en <= 0;
                      end
                      
                      STATE_SEND_DATA: begin
                          wr_en <= 1;
                          i2c_sda <= temp_data_in [bit_count];
                      end
                      
                      STATE_SEND_RECEIVE_ACK: begin
                         wr_en <= (read_write) ? 1'b1 : 1'b0;
                         i2c_sda <= 0;
                      end
                      
                      STATE_STOP: begin
                            wr_en <=1;
                            i2c_sda <=1;
                      end
                     
                endcase 
           end     
   end
   
   
   
   
   
   
        

endmodule  