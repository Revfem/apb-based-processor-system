`timescale 1ns / 1ps

/**
 * @module PWM_APB
 * @brief APB-accessible PWM peripheral.
 *
 * - Configurable PWM using registers mapped via APB interface:
 *   - 0x0 : configure (1 = disabled, 0 = enabled)
 *   - 0x1 : limit_period (PWM period)
 *   - 0x2 : limit_duty   (PWM duty cycle)
 * - Generates `pwm_out` signal
 * - APB read/write support with pready always 1
 */

module PWM_APB(
    input  logic        pclk,
    input  logic        preset,
    
    input  logic [9:0]  paddr,
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [15:0] pwdata,
    
    output logic [15:0] prdata,
    output logic        pready,
    output logic        pwm_out
);

    // Registers
    logic configure;
    logic [15:0] limit_period, limit_duty;

    // Peripheral always ready
    assign pready = 1'b1;

    // Write registers
    always_ff @(posedge pclk or posedge preset) begin
        if (preset) begin
            configure    <= 1'b1;   // default disabled
            limit_period <= 16'd0;
            limit_duty   <= 16'd0;
        end
        else if (psel && penable && pwrite && pready) begin
            case (paddr)
                10'd0: configure    <= pwdata[0];
                10'd1: limit_period <= pwdata;
                10'd2: limit_duty   <= pwdata;
                default: ; // ignore
            endcase
        end
    end

    // Read registers
    always_comb begin
        prdata = 16'd0;
        if (psel && penable && !pwrite && pready) begin
            case (paddr)
                10'd0: prdata = {15'd0, configure};
                10'd1: prdata = limit_period;
                10'd2: prdata = limit_duty;
                default: prdata = 16'd0;
            endcase
        end
    end

    // PWM counter
    logic [15:0] counter;
    always_ff @(posedge pclk or posedge preset) begin
        if (preset || configure || counter == limit_period - 1) begin
            counter <= 16'd0;
        end else begin
            counter <= counter + 1;
        end
    end

    // PWM output: high when counter < duty, low otherwise
    assign pwm_out = !configure ? (counter < limit_duty) : 1'b0;

endmodule
