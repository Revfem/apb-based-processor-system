`timescale 1ns / 1ps

/**
 * @module PROCESSOR
 * @brief Simplified processor core integrating RALU, Control Block, and Program Counter.
 *
 * This module represents the processor core which:
 * - Reads instructions from instruction memory
 * - Performs arithmetic, logic, and memory operations using the RALU
 * - Generates control signals through the Control Block
 * - Manages program flow with the PC module
 *
 * @inputs
 *   clk                  : Clock signal
 *   rst                  : Synchronous reset
 *   block_pc             : Block PC update when high
 *   instr_mem_data_read  : 32-bit instruction read from instruction memory
 *   data_mem_data_read   : 16-bit data read from data memory
 *
 * @outputs
 *   data_mem_addr_read   : Address to read from data memory
 *   data_mem_addr_write  : Address to write to data memory
 *   data_mem_data_write  : Data to write to data memory
 *   instr_mem_addr_read  : Address to read from instruction memory (PC output)
 *   data_mem_w_en        : Data memory write enable
 */

module PROCESSOR (
    input  logic        clk,
    input  logic        rst,
    input  logic        block_pc,
    input  logic [31:0] instr_mem_data_read,
    input  logic [15:0] data_mem_data_read,
    output logic [15:0] data_mem_addr_read,
    output logic [15:0] data_mem_addr_write,
    output logic [15:0] data_mem_data_write,
    output logic [7:0]  instr_mem_addr_read,
    output logic        data_mem_w_en
);

    // Internal signals
    logic r_zero_flag;  // Zero flag from ALU
    logic r_w_en;       // RALU write enable
    logic r_dj;         // Jump signal
    logic r_pc_en;      // PC enable

    // RALU instantiation
    RALU ralu0 (
        .clk(clk),
        .opcode(instr_mem_data_read[31:28]),
        .addr_operand0(instr_mem_data_read[23:20]),
        .addr_operand1(instr_mem_data_read[19:16]),
        .w_en(r_w_en),
        .addr_result(instr_mem_data_read[27:24]),
        .data_mem_data_read(data_mem_data_read),
        .instr_value(instr_mem_data_read[15:0]),
        .operand0(data_mem_addr_read),
        .zero_flag(r_zero_flag),
        .operand1(data_mem_addr_write),
        .result(data_mem_data_write)
    );

    // Control Block instantiation
    CONTROL_BLOCK control_block0 (
        .opcode(instr_mem_data_read[31:28]),
        .zero_flag(r_zero_flag),
        .ralu_w_en(r_w_en),
        .pc_en(r_pc_en),
        .do_jump(r_dj),
        .data_mem_w_en(data_mem_w_en)
    );    
    
    // Program Counter instantiation
    PC pc_0 (
        .clk(clk),
        .rst(rst),
        .block_pc(block_pc),
        .en(r_pc_en),
        .do_jump(r_dj),
        .jump_value(data_mem_data_write),
        .pc(instr_mem_addr_read)
    );

endmodule
