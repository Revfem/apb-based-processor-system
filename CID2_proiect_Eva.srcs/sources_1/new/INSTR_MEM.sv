`timescale 1ns / 1ps

/**
 * @module INSTR_MEM
 * @brief 8-bit addressed instruction memory for the processor.
 *
 * - Memory width: 32 bits (one instruction per location)
 * - Memory depth: 256 instructions (2^8)
 * - Asynchronous read
 *
 * @inputs
 *   addr_read : 8-bit instruction address
 *
 * @outputs
 *   data_read : 32-bit instruction output
 */

module INSTR_MEM(
    input  logic [7:0]  addr_read,
    output logic [31:0] data_read
);

    // Memory array: 256 x 32-bit
    logic [31:0] mem_instr [0:255];

    // Asynchronous read
    assign data_read = mem_instr[addr_read];

endmodule
