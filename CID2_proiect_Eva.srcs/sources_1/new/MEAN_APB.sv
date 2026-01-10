`timescale 1ns / 1ps

/**
 * @module MEAN_APB
 * @brief APB-accessible peripheral to compute the mean of 4 input values.
 *
 * - Registers mapped via APB:
 *   - 0x0 : control (start / done)
 *   - 0x1 : data_a
 *   - 0x2 : data_b
 *   - 0x3 : data_c
 *   - 0x4 : data_d
 *   - 0x5 : result (read-only)
 * - Computes result = (data_a + data_b + data_c + data_d)/4
 * - FSM performs sequential addition
 * - APB pready is 0 during computation
 */

module MEAN_APB(
    input  logic        pclk,
    input  logic        preset,
    input  logic        psel,
    input  logic [9:0]  paddr,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [15:0] pwdata,
    
    output logic        pready,
    output logic [15:0] prdata
);

    // Registers
    logic [15:0] data_a, data_b, data_c, data_d;
    logic [15:0] result;
    logic        start, done;

    // FSM states
    typedef enum logic [2:0] {IDLE, ADD_A, ADD_B, ADD_C, ADD_D, FINISH} state_t;
    state_t state, next_state;

    logic [17:0] sum; // 4*65535 fits in 18 bits

    // -------------------------------
    // Sequential logic (APB write + FSM)
    // -------------------------------
    always_ff @(posedge pclk or posedge preset) begin
        if (preset) begin
            start  <= 0;
            done   <= 0;
            data_a <= 0;
            data_b <= 0;
            data_c <= 0;
            data_d <= 0;
            result <= 0;
            sum    <= 0;
            state  <= IDLE;
        end else begin
            // 1. APB write
            if (psel && penable && pwrite) begin
                case (paddr)
                    10'd0: begin start <= pwdata[0]; done <= 0; end
                    10'd1: data_a <= pwdata;
                    10'd2: data_b <= pwdata;
                    10'd3: data_c <= pwdata;
                    10'd4: data_d <= pwdata;
                endcase
            end

            // 2. FSM
            state <= next_state;
            case (state)
                IDLE:  if (start) sum <= 0;
                ADD_A: sum <= sum + data_a;
                ADD_B: sum <= sum + data_b;
                ADD_C: sum <= sum + data_c;
                ADD_D: sum <= sum + data_d;
                FINISH: begin
                    result <= sum[17:2]; // divide by 4
                    done   <= 1;
                    start  <= 0;
                end
            endcase
        end
    end

    // -------------------------------
    // FSM next state and pready
    // -------------------------------
    always_comb begin
        next_state = state;
        pready     = 1;

        case(state)
            IDLE:    if (start) begin next_state = ADD_A; pready = start ? 0 : 1; end
            ADD_A:   begin next_state = ADD_B; pready = 0; end
            ADD_B:   begin next_state = ADD_C; pready = 0; end
            ADD_C:   begin next_state = ADD_D; pready = 0; end
            ADD_D:   begin next_state = FINISH; pready = 0; end
            FINISH:  begin next_state = IDLE; pready = 1; end
        endcase
    end

    // -------------------------------
    // APB read logic
    // -------------------------------
    always_comb begin
        prdata = 16'd0;
        if (psel && !pwrite) begin
            case (paddr)
                10'd0: prdata = {14'd0, done, start};
                10'd1: prdata = data_a;
                10'd2: prdata = data_b;
                10'd3: prdata = data_c;
                10'd4: prdata = data_d;
                10'd5: prdata = result;
            endcase
        end
    end

endmodule
