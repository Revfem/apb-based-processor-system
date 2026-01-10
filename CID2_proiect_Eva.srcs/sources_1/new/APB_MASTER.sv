`timescale 1ns / 1ps

/**
 * @module APB_MASTER
 * @brief Simplified APB Master for interfacing processor with APB peripherals.
 *
 * Implements a 3-state APB protocol: IDLE, SETUP, ACCESS.
 * Supports read and write transfers with blocking signal for the processor.
 *
 * Addressing:
 * - Data memory has 1024 locations (16-bit each)
 * - Only 10 LSB are used for address (bits 9:0)
 * - Upper 6 bits of processor address (15:10) can be used later to select peripherals
 *
 * @inputs
 *   clk                 : Clock signal
 *   rst                 : Synchronous reset
 *   data_mem_addr_read  : 16-bit address for reading from memory (only 10 LSB used)
 *   data_mem_addr_write : 16-bit address for writing to memory (only 10 LSB used)
 *   data_mem_data_write : Data to write to memory
 *   wr_transfer         : Write transfer request
 *   rd_transfer         : Read transfer request
 *   prdata              : Data read from peripheral
 *   pready              : Peripheral ready signal
 *
 * @outputs
 *   data_mem_data_read : Data read from memory
 *   block_pc           : Blocks processor PC during APB transfer
 *   paddr              : 10-bit APB address (bits 9:0 used for 1024 locations)
 *   psel               : APB select
 *   penable            : APB enable
 *   pwrite             : APB write
 *   pwdata             : APB write data
 **/
module APB_MASTER (
    input  logic        clk,
    input  logic        rst, 
    
    input  logic [15:0] data_mem_addr_read,   // Only 10 LSB used
    input  logic [15:0] data_mem_addr_write,  // Only 10 LSB used
    input  logic [15:0] data_mem_data_write,
    output logic [15:0] data_mem_data_read,
    
    input  logic        wr_transfer,
    input  logic        rd_transfer,
    output logic        block_pc,
    
    output logic [9:0]  paddr,                // 10-bit APB address for 1024 locations
    output logic        psel,
    output logic        penable,
    output logic        pwrite,
    output logic [9:0]  pwdata,
    input  logic [9:0]  prdata,
    input  logic        pready
);


    // APB FSM states
    localparam IDLE   = 2'b00;
    localparam ACCESS = 2'b01;
    localparam SETUP  = 2'b10;

    logic [1:0] state, next_state;

    // State register
    always_ff @(posedge clk or posedge rst) begin 
        if (rst) 
            state <= IDLE; 
        else 
            state <= next_state; 
    end 

    // Next state logic
    always_comb begin 
        next_state = state; 
        case (state) 
            IDLE: begin 
                if (wr_transfer || rd_transfer) 
                    next_state = SETUP; 
            end
            SETUP: next_state = ACCESS;
            ACCESS: if (pready) next_state = IDLE;
            default: next_state = IDLE;
        endcase 
    end

    // Output logic
    always_comb begin
        // Default assignments
        penable  = 1'b0;
        psel     = 1'b0;
        paddr    = 10'd0;
        pwrite   = 1'b0;
        pwdata   = data_mem_data_write;
        block_pc = 1'b0;

        case (state)
            IDLE: block_pc = (wr_transfer || rd_transfer);

            SETUP: begin
                psel    = 1'b1;
                // Only 10 LSB of processor address are used for 1024 locations
                paddr   = wr_transfer ? data_mem_addr_write[9:0] : data_mem_addr_read[9:0];
                pwrite  = wr_transfer;
                block_pc = 1'b1;
            end
            
            ACCESS: begin
                psel    = 1'b1;
                penable = 1'b1;
                // Only 10 LSB of processor address are used for 1024 locations
                paddr   = wr_transfer ? data_mem_addr_write[9:0] : data_mem_addr_read[9:0];
                pwrite  = wr_transfer;
                block_pc = !pready;
            end
            
        endcase
    end

// Capture data on read when peripheral ready
    always_ff @(posedge clk or posedge rst) begin
            if (rst)
                data_mem_data_read <= 16'd0;
            else if (state == ACCESS && rd_transfer && pready)
                data_mem_data_read <= prdata;
            
    end
endmodule
