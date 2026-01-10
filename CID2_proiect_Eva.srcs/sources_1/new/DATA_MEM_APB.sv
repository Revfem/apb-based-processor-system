`timescale 1ns / 1ps

/**
 * @module DATA_MEM_APB
 * @brief APB-accessible data memory module.
 *
 * Provides a bridge between APB_MASTER and the internal DATA_MEM.
 * - Memory has 1024 locations (16-bit each), so APB address is 10 bits
 * - Upper 6 bits of internal address are set to 0
 * - Supports synchronous write and combinational read
 */

module DATA_MEM_APB(
    input  logic        pclk,
    input  logic        preset,
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [9:0]  paddr,
    input  logic [15:0] pwdata,
    output logic [15:0] prdata,
    output logic        pready
);

    // Internal signals
    logic [15:0] data_read;    
    logic [15:0] addr_read, addr_write;
    logic w_en;

    // Write enable: active when APB is writing
    assign w_en = psel && penable && pwrite;

    // Map 10-bit APB address to 16-bit internal memory address
    // Upper 6 bits set to 0
    assign addr_read  = {6'd0, paddr};
    assign addr_write = {6'd0, paddr};

    // Instantiate DATA_MEM
    DATA_MEM data_mem0(
        .clk(pclk),
        .addr_read(addr_read),
        .addr_write(addr_write),
        .data_write(pwdata),
        .w_en(w_en),
        .data_read(data_read)
    );

    // APB peripheral is always ready (simple memory)
    assign pready = 1'b1;

    // Read data: combinational logic
    always_comb begin
        if (psel && !pwrite)
            prdata = data_read;
        else
            prdata = 16'd0;
    end

endmodule
