`timescale 1ns / 1ps

/**
 * @module DUT
 * @brief Top-level module connecting PROCESSOR_APB with APB peripherals and instruction memory.
 *
 * Peripherals:
 * - DATA_MEM_APB
 * - PWM_APB
 * - BTN_APB
 * - MEAN_APB
 * 
 * Instruction memory: INSTR_MEM
 *
 * APB peripheral selection via `periferal_select` (bits [11:10] of address):
 * 00 -> DATA_MEM
 * 01 -> PWM
 * 10 -> BTN
 * 11 -> MEAN
 */
module DUT(
    input logic clk,
    input logic rst,
    input logic [3:0] btn_in
);

    // Processor <-> Instr_mem
    logic [7:0]  procesor0_X_instr_mem_addr_read;
    logic [31:0] instr_mem0_X_data_read;

    // APB signals
    logic        psel, penable, pwrite;
    logic [9:0]  paddr;
    logic [15:0] pwdata;
    logic        pclk, preset;
    logic [1:0]  periferal_select;

    // APB read data and ready
    logic [15:0] prdata;
    logic [15:0] prdata_mem, prdata_pwm, prdata_btn, prdata_mean;
    logic        pready;
    logic        pready_mem, pready_pwm, pready_btn, pready_mean;

    logic pwm_out;
    logic psel_mem, psel_pwm, psel_btn, psel_mean;

    // Peripheral selection logic
    always_comb begin
        case (periferal_select)
            2'b00: pready = pready_mem;
            2'b01: pready = pready_pwm;
            2'b10: pready = pready_btn;
            2'b11: pready = pready_mean;
            default: pready = 1'b1;
        endcase
    end

    always_comb begin
        psel_mem  = 1'b0;
        psel_pwm  = 1'b0;
        psel_btn  = 1'b0;
        psel_mean = 1'b0;
        if (psel) begin
            case (periferal_select)
                2'b00: psel_mem  = 1'b1;
                2'b01: psel_pwm  = 1'b1;
                2'b10: psel_btn  = 1'b1;
                2'b11: psel_mean = 1'b1;
            endcase
        end
    end

    always_comb begin
        case (periferal_select)
            2'b00: prdata = prdata_mem;
            2'b01: prdata = prdata_pwm;
            2'b10: prdata = prdata_btn;
            2'b11: prdata = prdata_mean;
            default: prdata = 16'd0;
        endcase
    end

    // Processor APB
    PROCESSOR_APB PROCESSOR_APB0(
        .clk(clk),
        .rst(rst),
        .instr_mem_data_read(instr_mem0_X_data_read),
        .pready(pready),
        .prdata(prdata),
        .instr_mem_addr_read(procesor0_X_instr_mem_addr_read),
        .psel(psel),
        .penable(penable),
        .pwrite(pwrite),
        .paddr(paddr),
        .pwdata(pwdata),
        .pclk(pclk),
        .preset(preset),
        .periferal_select(periferal_select)
    );

    // Data memory peripheral
    DATA_MEM_APB DATA_MEM_APB0(
        .pclk(pclk),
        .preset(preset),
        .psel(psel_mem),
        .penable(penable),
        .pwrite(pwrite),
        .paddr(paddr),
        .pwdata(pwdata),
        .prdata(prdata_mem),
        .pready(pready_mem)
    );

    // PWM peripheral
    PWM_APB PWM_APB0(
        .pclk(pclk),
        .preset(preset),
        .paddr(paddr),
        .psel(psel_pwm),
        .penable(penable),
        .pwrite(pwrite),
        .pwdata(pwdata),
        .prdata(prdata_pwm),
        .pready(pready_pwm),
        .pwm_out(pwm_out)
    );

    // Button peripheral
    BTN_APB BTN_APB0(
        .pclk(pclk),
        .preset(preset),
        .paddr(paddr),
        .psel(psel_btn),
        .penable(penable),
        .pwrite(pwrite),
        .pwdata(pwdata),
        .prdata(prdata_btn),
        .pready(pready_btn),
        .btn_in(btn_in)
    );

    // Mean calculation peripheral
    MEAN_APB MEAN_APB0(
        .pclk(pclk),
        .preset(preset),
        .psel(psel_mean),
        .paddr(paddr),
        .penable(penable),
        .pwrite(pwrite),
        .pwdata(pwdata),
        .pready(pready_mean),
        .prdata(prdata_mean)
    );

    // Instruction memory
    INSTR_MEM instr_mem0(
        .addr_read(procesor0_X_instr_mem_addr_read),
        .data_read(instr_mem0_X_data_read)
    );

endmodule
