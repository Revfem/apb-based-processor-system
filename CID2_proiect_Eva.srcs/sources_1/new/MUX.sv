`timescale 1ns / 1ps

/**
 * @module MUX
 * @brief 16-to-1 multiplexer for 16-bit inputs.
 *
 * This module selects one of 16 input operands based on a 4-bit select signal.
 *
 * @inputs
 *   in0 - in15 : 16-bit data inputs
 *   sel        : 4-bit select signal
 *
 * @outputs
 *   out        : Selected 16-bit output
 */
module MUX (
    input  logic [15:0] in0,
    input  logic [15:0] in1,
    input  logic [15:0] in2,
    input  logic [15:0] in3,
    input  logic [15:0] in4,
    input  logic [15:0] in5,
    input  logic [15:0] in6,
    input  logic [15:0] in7,
    input  logic [15:0] in8,
    input  logic [15:0] in9,
    input  logic [15:0] in10,
    input  logic [15:0] in11,
    input  logic [15:0] in12,
    input  logic [15:0] in13,
    input  logic [15:0] in14,
    input  logic [15:0] in15,
    input  logic [3:0]  sel,
    output logic [15:0] out
);

    // 16-to-1 multiplexer
    always_comb begin
        case (sel)
            4'd0 : out = in0;
            4'd1 : out = in1;
            4'd2 : out = in2;
            4'd3 : out = in3;
            4'd4 : out = in4;
            4'd5 : out = in5;
            4'd6 : out = in6;
            4'd7 : out = in7;
            4'd8 : out = in8;
            4'd9 : out = in9;
            4'd10: out = in10;
            4'd11: out = in11;
            4'd12: out = in12;
            4'd13: out = in13;
            4'd14: out = in14;
            4'd15: out = in15;
            default: out = 16'd0;
        endcase
    end        

endmodule
