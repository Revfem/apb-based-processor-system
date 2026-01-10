`timescale 1ns / 1ps

/**
 * @module BTN_APB
 * @brief APB-accessible button input peripheral.
 *
 * - 4-bit button input
 * - Button state is captured on rising edge of pclk
 * - Provides APB read access
 * - Peripheral is always ready
 */

module BTN_APB(
    input  logic        pclk,
    input  logic        preset,
    
    input  logic [9:0]  paddr,    // Not used, single register
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [15:0] pwdata,   // Not used
    
    output logic [15:0] prdata,
    output logic        pready,
    
    input  logic [3:0]  btn_in
);

    // Register to store button states
    logic [3:0] btn_reg;

    // Capture button states on rising edge of clock or reset
    always_ff @(posedge pclk or posedge preset) begin
        if (preset)
            btn_reg <= 4'd0;
        else
            btn_reg <= btn_in;
    end

    // Peripheral always ready
    assign pready = 1'b1;

    // Read button register via APB
    always_comb begin
        if (psel && penable && !pwrite && pready)
            prdata = {12'd0, btn_reg}; // Button states in LSB
        else
            prdata = 16'd0;
    end 

endmodule
