`timescale 1ns / 1ps

/**
 * @module PC
 * @brief 8-bit Program Counter with synchronous reset, enable, and jump support.
 *
 * The PC increments by 1 each clock cycle when enabled, unless a jump is requested.
 *
 * @inputs
 *   clk        : Clock signal
 *   rst        : Synchronous reset
 *   block_pc   : Blocks PC update when high
 *   en         : Enable PC update
 *   do_jump    : Execute jump
 *   jump_value : Jump target address
 *
 * @outputs
 *   pc : Current program counter value
 */
module PC (
    input  logic       clk,
    input  logic       rst,
    input  logic       block_pc,
    input  logic       en,
    input  logic       do_jump,
    input  logic [7:0] jump_value,
    output logic [7:0] pc
);

    always_ff @(posedge clk) begin
        if (rst) begin
            pc <= 8'd0;  // Reset PC to 0
        end
        else if (en && !block_pc) begin
            if (do_jump) begin
                pc <= jump_value;  // Jump to target
            end
            else begin
                pc <= pc + 8'd1;   // Increment PC
            end
        end
    end

endmodule
