`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Ruturajsinh Chauhan
// Module Name: i2c_slave
// Project Name: FPGA Address Translator for I2C Communication
// 
// Description: 
// I2C Slave device implementation with configurable address.
// Responds to master commands when its address is matched.
// Supports both read and write operations with internal memory register.
// Automatically detects START and STOP conditions.
// 
// Features:
//   - Configurable 7-bit slave address (default: 48)
//   - Internal 8-bit memory register for data storage
//   - Automatic START/STOP condition detection
//   - ACK generation on address match
//   - Predefined data transmission (send_data = 12)
// 
// Parameters:
//   address       - 7-bit slave address (default: 48)
//   address_width - Width of address field (default: 7)
// 
// Ports:
//   SCL - I2C clock line (input/inout)
//   SDA - I2C data line (bidirectional)
//
//////////////////////////////////////////////////////////////////////////////////

module i2c_slave #(parameter  address = 7'd48, address_width = 3'd7) (
inout SCL,
inout SDA
);

    reg i2c_sda;
    reg [2:0] state;
    reg [7:0] temp_address;
    reg [7:0] mem;
    reg [3:0] bit_count;
    reg [7:0] send_data = 8'd12;
    reg wr_en =0;
    reg start = 0;
    reg stop = 0;
    
    // FSM state definitions
    localparam STATE_IDLE = 3'd0;
    localparam STATE_READ_ADDR = 3'd1;
    localparam STATE_SEND_ACK = 3'd2;
    localparam STATE_READ_DATA = 3'd3;
    localparam STATE_WRITE_DATA = 3'd4;
    localparam STATE_SEND_RECEIVE_ACK = 3'd5;
    
    // SDA output: slave drives when wr_en=1, high-Z otherwise
    assign SDA = (wr_en) ? i2c_sda : 1'bz;
    
    // START condition detection: SDA falling edge when SCL is high
    always @(negedge SDA) begin
        if(start == 0 && SCL == 1) begin
          state <= STATE_READ_ADDR;
          start <= 1;
          wr_en <= 0;
          bit_count <= 7;
        end
    end
    
    // Arm STOP detection on SCL rising edge
    always @(posedge SCL) begin 
        if(stop == 0) stop <=1;
    end
    
    // STOP condition detection: SDA rising edge when SCL is high
    always @(posedge  SDA) begin
      if(stop ==1 && SCL ==1) begin
        stop <=0;
        start <=0;
        state <= STATE_IDLE;
      end
    end 
    
    // FSM state machine - posedge SCL: sample data and update state
    always @( posedge SCL) begin 
          if(start) begin
              case (state)
              
                  STATE_IDLE:begin
                   state <= STATE_IDLE;
                  end  
                  
                  STATE_READ_ADDR:begin
                        temp_address[bit_count] <= SDA;
                        
                        if(bit_count == 0) begin
                         state <= STATE_SEND_ACK;
    
                         if(temp_address[7:1] == address) state <= STATE_SEND_ACK;
                         else  state <= STATE_IDLE;
                         
                         bit_count <= 7;
                        end else
                        bit_count <= bit_count -1;
                  
                  end
                  
                  STATE_SEND_ACK:begin
                         
                         if(temp_address[0]) state <= STATE_READ_DATA;
                         else  state <= STATE_WRITE_DATA;
                  
                  end
                  
                  STATE_READ_DATA:begin
                        
                        if(bit_count == 0) begin
                         state <= STATE_SEND_RECEIVE_ACK;
                         bit_count <=7;
                        end else 
                        bit_count <= bit_count - 1;
                  
                  end
                  
                  STATE_WRITE_DATA:begin
                        mem[bit_count] <= SDA;
                        
                        if(bit_count == 0) begin
                         state <= STATE_SEND_RECEIVE_ACK;
                         bit_count <=7;
                        end else 
                        bit_count <= bit_count - 1;
                  
                  end
                  
                  STATE_SEND_RECEIVE_ACK:begin
                    state <= STATE_READ_ADDR;
                  end
                  
              endcase 
          end
    end
    
    // FSM output logic - negedge SCL: update SDA and control signals
    always @( negedge SCL) begin 
          if(start) begin
              case (state)
              
                  STATE_IDLE:begin
                     wr_en <= 0;
                  end  
                  
                  STATE_READ_ADDR:begin
                      wr_en <= 0;
                  end
                  
                  STATE_SEND_ACK:begin
                       wr_en <= 1;
                       i2c_sda <=0;
                  end
                  
                  STATE_READ_DATA:begin
                       wr_en <= 1;
                       i2c_sda <= send_data[bit_count];
                  end
                  
                  STATE_WRITE_DATA:begin
                       wr_en <= 0;
                  end
                  
                  STATE_SEND_RECEIVE_ACK:begin
                       wr_en <= (temp_address[0])? 1'b0 : 1'b1;
                       i2c_sda <= 0;
                  end
                  
         
              endcase 
          end
    end
   

endmodule 