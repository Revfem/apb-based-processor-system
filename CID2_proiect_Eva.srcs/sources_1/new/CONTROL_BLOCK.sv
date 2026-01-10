`timescale 1ns / 1ps

/**
 * @module CONTROL_BLOCK
 * @brief Generates control signals for processor datapath based on opcode and zero flag.
 *
 * This module outputs control signals for:
 * - RALU write enable
 * - Program counter enable
 * - Jump execution
 * - Data memory write enable
 *
 * @inputs
 *   opcode    : 4-bit instruction code
 *   zero_flag : Zero flag from ALU
 *
 * @outputs
 *   ralu_w_en     : Enable writing to RALU
 *   pc_en         : Enable program counter increment
 *   do_jump       : Execute jump
 *   data_mem_w_en : Enable writing to data memory
 */
module CONTROL_BLOCK (
    input  logic [3:0] opcode,
    input  logic       zero_flag,
    output logic       ralu_w_en,
    output logic       pc_en,
    output logic       do_jump,
    output logic       data_mem_w_en
);

    always_comb begin
        // Default values
        ralu_w_en     = 1'b0;
        pc_en         = 1'b1;
        do_jump       = 1'b0;
        data_mem_w_en = 1'b0;

        case(opcode)
            4'd0  : begin pc_en = 1'b0; end                 // NOP
            4'd1,4'd2,4'd3,4'd4,4'd6,4'd7,4'd8,4'd10,4'd14 : ralu_w_en = 1'b1; // ALU ops
            4'd5,4'd9       : ralu_w_en = 1'b0;            // Not writing to RALU
            4'd11           : do_jump = 1'b1;              // JMP
            4'd12           : do_jump = zero_flag ? 1'b1 : 1'b0; // JMPZ
            4'd13           : data_mem_w_en = 1'b1;        // WRITE MEM
            4'd15           : begin pc_en = 1'b0; end      // HALT
            default         : ; // defaults already set
        endcase
    end

endmodule
