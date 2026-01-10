`timescale 1ns / 1ps

module test_bench();

    // Clock and reset
    logic clk_tb;
    logic rst_tb;  
    logic [3:0] btn_in;

    // Instantiate DUT
    DUT dut(
        .clk(clk_tb),
        .rst(rst_tb),
        .btn_in(btn_in)    
    );   

    // Clock generation: 100 MHz
    initial begin
        clk_tb = 0;
        forever #5 clk_tb = ~clk_tb;
    end  

    // Reset generation
    initial begin
        rst_tb <= 1;
        @(posedge clk_tb);
        rst_tb <= 0;
    end 

    // Main stimulus
    initial begin
        // Load MEAN peripheral addresses
        dut.instr_mem0.mem_instr[0] = 32'b1010_0000_0000_0000_0000_1100_0000_0000; // R0 = 3072 - configure reg
        dut.instr_mem0.mem_instr[1] = 32'b1010_0001_0000_0000_0000_1100_0000_0001; // R1 = 3073 - data_a
        dut.instr_mem0.mem_instr[2] = 32'b1010_0010_0000_0000_0000_1100_0000_0010; // R2 = 3074 - data_b
        dut.instr_mem0.mem_instr[3] = 32'b1010_0011_0000_0000_0000_1100_0000_0011; // R3 = 3075 - data_c
        dut.instr_mem0.mem_instr[4] = 32'b1010_0100_0000_0000_0000_1100_0000_0100; // R4 = 3076 - data_d
        dut.instr_mem0.mem_instr[5] = 32'b1010_0101_0000_0000_0000_1100_0000_0101; // R5 = 3077 - result

        // Load values into registers
        dut.instr_mem0.mem_instr[6] = 32'b1010_0110_0000_0000_0000_0000_0000_1010; // R6 = 10
        dut.instr_mem0.mem_instr[7] = 32'b1010_0111_0000_0000_0000_0000_0001_0100; // R7 = 20
        dut.instr_mem0.mem_instr[8] = 32'b1010_1000_0000_0000_0000_0000_0001_1110; // R8 = 30
        dut.instr_mem0.mem_instr[9] = 32'b1010_1001_0000_0000_0000_0000_0010_1000; // R9 = 40

        // Write values into MEAN_APB
        dut.instr_mem0.mem_instr[10] = 32'b1101_0000_0110_0001_0000_0000_0000_0000; // MEM[R1] = R6
        dut.instr_mem0.mem_instr[11] = 32'b1101_0000_0111_0010_0000_0000_0000_0000; // MEM[R2] = R7
        dut.instr_mem0.mem_instr[12] = 32'b1101_0000_1000_0011_0000_0000_0000_0000; // MEM[R3] = R8
        dut.instr_mem0.mem_instr[13] = 32'b1101_0000_1001_0100_0000_0000_0000_0000; // MEM[R4] = R9

        // Start calculation
        dut.instr_mem0.mem_instr[14] = 32'b1010_1010_0000_0000_0000_0000_0000_0001; // R10 = 1
        dut.instr_mem0.mem_instr[15] = 32'b1101_0000_1010_0000_0000_0000_0000_0000; // MEM[R0] = R10


        // Read result
        dut.instr_mem0.mem_instr[16] = 32'b1110_1011_0101_0000_0000_0000_0000_0000; // R11 = MEM[R5]

        // HALT
        dut.instr_mem0.mem_instr[19] = 32'b1111_0000_0000_0000_0000_0000_0000_0000;

        // Wait enough cycles for calculation to complete
        repeat(50) @(posedge clk_tb);

        // Print MEAN result
        $display("=== MEAN Test ===");
        $display("Expected: 25");
        $display("MEAN result = %0d", dut.MEAN_APB0.result);

        $stop;
    end

endmodule
