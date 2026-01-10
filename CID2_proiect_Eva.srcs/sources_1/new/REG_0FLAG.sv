`timescale 1ns / 1ps

/**
 * @module REG_0FLAG
 * @brief Single-bit register for storing flag values (e.g., zero flag).
 *
 * This module stores a 1-bit input on the rising edge of the clock
 * and outputs it as a registered value.
 *
 * @inputs
 *   clk : Clock signal
 *   in  : Input flag value
 *
 * @outputs
 *   out : Registered flag value
 */
module REG_0FLAG (
    input  logic clk,
    input  logic in,
    output logic out
);

    // Simple synchronous register
    always_ff @(posedge clk) begin
        out <= in;
    end

endmodule
