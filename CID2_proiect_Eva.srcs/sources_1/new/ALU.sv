`timescale 1ns / 1ps

/**
 * @module ALU
 * @brief 16-bit Arithmetic Logic Unit with opcode-based operations and zero flag.
 *
 * Supports arithmetic, logical, and memory-related operations based on a 4-bit opcode.
 *
 * @inputs
 *   opcode   : 4-bit operation code
 *   operand0 : First 16-bit operand
 *   operand1 : Second 16-bit operand
 *
 * @outputs
 *   result : 16-bit result of the operation
 *   zero   : 1 if result is zero, 0 otherwise
 *
 * Supported operations:
 * | Opcode | Operation | Description |
 * |--------|-----------|-------------|
 * | 0      | NOP       | No operation |
 * | 1      | ADD       | R[dest] = R[op0] + R[op1] |
 * | 2      | SUB       | R[dest] = R[op0] - R[op1] |
 * | 3      | MULT      | R[dest] = R[op0] * R[op1] |
 * | 4      | SHIFT     | R[dest] = R[op1] >> 1 |
 * | 5      | ---       | Not implemented |
 * | 6      | AND       | R[dest] = R[op0] & R[op1] |
 * | 7      | OR        | R[dest] = R[op0] | R[op1] |
 * | 8      | XOR       | R[dest] = R[op0] ^ R[op1] |
 * | 9      | ---       | Not implemented |
 * | 10     | VALUE LOAD| R[dest] = value_from_instr (passed via operand1) |
 * | 11     | JMP       | PC = value_from_instr (operand1) |
 * | 12     | JMPZ      | If zero flag set: PC = value_from_instr |
 * | 13     | WRITE MEM | mem[R[op1]] = R[op0] |
 * | 14     | READ MEM  | R[dest] = mem[R[op0]] |
 * | 15     | HALT      | PC = PC (stop execution) |
 */
module ALU (
    input  logic [3:0]  opcode,
    input  logic [15:0] operand0,
    input  logic [15:0] operand1,
    output logic        zero,
    output logic [15:0] result
);

    // Zero flag: 1 if result is zero
    assign zero = (result == 16'd0);

    // Combinational ALU logic
    always_comb begin
        case (opcode)
            4'd0  : result = operand0;          // NOP
            4'd1  : result = operand0 + operand1; // ADD
            4'd2  : result = operand0 - operand1; // SUB
            4'd3  : result = operand0 * operand1; // MULT
            4'd4  : result = operand1 >> 1;       // SHIFT right
            4'd5  : result = 16'd0;               // Not implemented
            4'd6  : result = operand0 & operand1; // AND
            4'd7  : result = operand0 | operand1; // OR
            4'd8  : result = operand0 ^ operand1; // XOR
            4'd9  : result = 16'd0;               // Not implemented
            4'd10 : result = operand1;            // VALUE LOAD
            4'd11 : result = operand1;            // JMP
            4'd12 : result = operand1;            // JMPZ
            4'd13 : result = operand0;            // WRITE MEM
            4'd14 : result = operand1;            // READ MEM
            4'd15 : result = 16'd0;               // HALT
            default: result = 16'd0;
        endcase
    end    

endmodule
