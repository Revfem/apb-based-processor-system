`timescale 1ns / 1ps

/**
 * @module DATA_MEM
 * @brief 16-bit synchronous write / asynchronous read memory.
 *
 * - 16-bit wide memory
 * - 65536 (2^16) locations
 * - Write occurs on rising edge of clock when `w_en` is high
 * - Read is combinational/asynchronous
 *
 * @inputs
 *   clk       : Clock signal
 *   addr_read : 16-bit read address
 *   addr_write: 16-bit write address
 *   data_write: Data to write
 *   w_en      : Write enable
 *
 * @outputs
 *   data_read : Data read from memory
 */

module DATA_MEM(
    input  logic        clk,
    input  logic [15:0] addr_read,
    input  logic [15:0] addr_write,
    input  logic [15:0] data_write,
    input  logic        w_en,
    output logic [15:0] data_read
);

    // Memory array: 2^16 x 16-bit
    logic [15:0] mem [0:2**16-1];

    // Synchronous write
    always_ff @(posedge clk) begin
        if (w_en) begin
            mem[addr_write] <= data_write;
        end
    end

    // Asynchronous read
    assign data_read = mem[addr_read];

endmodule
