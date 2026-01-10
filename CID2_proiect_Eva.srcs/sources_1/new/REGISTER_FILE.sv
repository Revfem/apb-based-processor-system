`timescale 1ns / 1ps

/**
 * @module REGISTER_FILE
 * @brief 16x16-bit register file with asynchronous read and synchronous write.
 *
 * This module implements a simple register file:
 * - 16 registers of 16-bit each
 * - Two read ports (operand0, operand1)
 * - One write port (w_en, addr_result, data_write)
 *
 * @inputs
 *   clk          : Clock signal
 *   addr_operand0: Address of first operand to read
 *   addr_operand1: Address of second operand to read
 *   w_en         : Write enable signal
 *   addr_result  : Address to write result
 *   data_write   : Data to write
 *
 * @outputs
 *   operand0     : Data from first read port
 *   operand1     : Data from second read port
 */
module REGISTER_FILE (
    input  logic        clk,
    input  logic [3:0]  addr_operand0,
    input  logic [3:0]  addr_operand1,
    output logic [15:0] operand0,
    output logic [15:0] operand1,
    input  logic        w_en,
    input  logic [3:0]  addr_result,
    input  logic [15:0] data_write
);

    // 16 registers of 16-bit each
    logic [15:0] register [15:0];

    // Synchronous write
    always_ff @(posedge clk) begin
        if (w_en) begin
            register[addr_result] <= data_write;
        end
    end

    // Asynchronous read
    always_comb begin
        operand0 = register[addr_operand0];
        operand1 = register[addr_operand1];
    end  

endmodule
