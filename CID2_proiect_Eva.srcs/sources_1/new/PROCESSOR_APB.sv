`timescale 1ns / 1ps

/**
 * @module PROCESSOR_APB
 * @brief Top-level processor with APB interface.
 *
 * Connects the PROCESSOR core with the APB_MASTER to access memory and peripherals.
 * Generates APB control signals and peripheral select bits.
 *
 * - Supports opcode STORE (13) and LOAD (14) for APB transfers
 * - Peripheral selection is based on upper address bits [11:10]
 */

module PROCESSOR_APB(
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr_mem_data_read,
    input  logic        pready,
    input  logic [15:0] prdata,
       
    output logic [7:0]  instr_mem_addr_read,
    output logic        psel,
    output logic        penable,
    output logic        pwrite,
    output logic [9:0]  paddr,
    output logic [15:0] pwdata,
       
    output logic        pclk,
    output logic        preset,
    output logic [1:0]  periferal_select
);

    // Assign clock/reset for APB
    assign pclk   = clk;
    assign preset = rst;

    // Processor <-> APB signals
    logic [15:0] processor0_data_mem_addr_read;
    logic [15:0] processor0_data_mem_addr_write;
    logic [15:0] processor0_data_mem_data_write;
    logic [15:0] master0_data_mem_data_read;
    logic        data_mem_w_en;
    logic        block_pc;
    logic        wr_transfer, rd_transfer;

    // Determine if current instruction is STORE or LOAD
    always_comb begin
        wr_transfer = 1'b0;
        rd_transfer = 1'b0;

        case (instr_mem_data_read[31:28])
            4'd13: wr_transfer = 1'b1; // STORE
            4'd14: rd_transfer = 1'b1; // LOAD
        endcase
    end

    // APB Master instantiation
    APB_MASTER APB_MASTER0(
        .clk(clk),
        .rst(rst), 
        .data_mem_addr_read(processor0_data_mem_addr_read),
        .data_mem_addr_write(processor0_data_mem_addr_write),
        .data_mem_data_write(processor0_data_mem_data_write),
        .data_mem_data_read(master0_data_mem_data_read),
        .wr_transfer(wr_transfer),
        .rd_transfer(rd_transfer),
        .block_pc(block_pc),
        .paddr(paddr),
        .psel(psel),
        .penable(penable),
        .pwrite(pwrite),
        .pwdata(pwdata),
        .prdata(prdata),
        .pready(pready)
    );

    // Processor instantiation
    PROCESSOR PROCESSOR0(
        .clk(clk),
        .rst(rst),
        .block_pc(block_pc),
        .instr_mem_data_read(instr_mem_data_read),
        .data_mem_data_read(master0_data_mem_data_read),
        .data_mem_addr_read(processor0_data_mem_addr_read),
        .data_mem_addr_write(processor0_data_mem_addr_write),
        .data_mem_data_write(processor0_data_mem_data_write),
        .instr_mem_addr_read(instr_mem_addr_read),
        .data_mem_w_en(data_mem_w_en)
    );    
    
    // Peripheral selection based on upper address bits [11:10]
    assign periferal_select = wr_transfer ? processor0_data_mem_addr_write[11:10] :
                               processor0_data_mem_addr_read[11:10];

endmodule
