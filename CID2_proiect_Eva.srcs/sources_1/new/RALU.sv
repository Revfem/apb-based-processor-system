`timescale 1ns / 1ps

module RALU(
    input logic clk,
    input logic [3:0] opcode,
    input logic [3:0] addr_operand0,
    input logic [3:0] addr_operand1,
    input logic w_en,
    input logic [3:0] addr_result,
    input logic [15:0] data_mem_data_read,
    input logic [15:0] instr_value,
    output logic [15:0] operand0,
   
    output logic zero_flag,
    output logic [15:0] operand1,
    output logic [15:0] result
    );
    
logic [15:0] reg_file_op1;
REGISTER_FILE reg_file0(
    .clk(clk),
    .addr_operand0(addr_operand0),
    .addr_operand1(addr_operand1),
    .operand0(operand0),
    .operand1(reg_file_op1),
    .w_en(w_en),
    .addr_result(addr_result),
    .data_write(result)
    
    );
 
MUX mux0(
    .in0(0), 
    .in1(reg_file_op1), 
    .in2(reg_file_op1), 
    .in3(reg_file_op1),
    .in4(reg_file_op1),
    .in5(0),
    .in6(reg_file_op1),
    .in7(reg_file_op1),
    .in8(reg_file_op1),
    .in9(0),
    .in10(instr_value),
    .in11(instr_value),
    .in12(instr_value),
    .in13(reg_file_op1),
    .in14(data_mem_data_read),
    .in15(0),
    .sel(opcode),
    .out(operand1)
        );
logic alu0_x0 ;         
ALU alu0(
    .opcode(opcode),
    .operand0(operand0),
    .operand1(operand1),
    .zero(alu0_x0),
    .result(result)
    );
 REG_0FLAG reg_flag0(
    .clk(clk),
    .in(alu0_x0),
    .out(zero_flag)
    );
        
endmodule
