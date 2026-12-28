`timescale 1ns/1ps

module tb_instruction_fetch;
    import utils::*;

    logic clk = 0,
          reset = 0,
          hold = 0,
          redirect = 0;
    logic [7:0] target,
                pc;
    logic [15:0] instruction;

    logic failed = 0;

    `include "clock_tasks.svh"

    program_counter pc0(.clk(clk),
                        .reset(reset),
                        .hold(hold),
                        .redirect(redirect),
                        .target(target),
                        .pc(pc));
    instruction_memory imem0(.addr(pc),
                             .instruction(instruction));

    always #5 clk = ~clk;

    task automatic is_instruction_equal(logic [15:0] value);
        is_equal(instruction, value, failed);
    endtask

    task automatic is_pc_equal(logic [7:0] value);
        is_equal(pc, value, failed);
    endtask

    task automatic sequential_fetch;
        print_test("Sequential fetch without special flags");
        reset = 1;
        hold = 0;
        redirect = 0;

        for(int i = 0; i < 5; i = i + 1) begin
            wait_for_update();
            is_pc_equal(i);
            case(i)
                0: begin
                    is_instruction_equal(16'h900A);
                    reset = 0;
                end
                1: is_instruction_equal(16'h9214);
                2: is_instruction_equal(16'h1020);
                3: is_instruction_equal(16'hB080);
                4: is_instruction_equal(16'hF000);
            endcase
        end
    endtask

    task automatic load_rom;
        $readmemh("programs/sums.hex", imem0.instructions_q);
    endtask

    task automatic hold_then_redirect;
        print_test("Sequential fetch with hold then redirect");
        reset = 1;
        hold = 0;
        redirect = 0;

        for(int i = 0; i < 6; i = i + 1) begin
            wait_for_update();
            case(i)
                0: begin
                    is_instruction_equal(16'h900A);
                    is_pc_equal(0);
                    reset = 0;
                end
                1: begin
                    is_instruction_equal(16'h9214);
                    is_pc_equal(1);
                end
                2: begin
                    is_instruction_equal(16'h1020);
                    is_pc_equal(2);
                    hold = 1;
                end
                3: begin
                    is_instruction_equal(16'h1020);
                    is_pc_equal(2);
                end
                4: begin
                    is_instruction_equal(16'h1020);
                    is_pc_equal(2);
                    redirect = 1;
                    target = 4;
                end
                5: begin
                    is_instruction_equal(16'hF000);
                    is_pc_equal(4);
                end
            endcase
        end
    endtask

    initial begin
        $dumpfile("build/instruction_fetch.vcd");
        $dumpvars(0, tb_instruction_fetch);
    end

    initial begin
        load_rom();
        sequential_fetch();
        hold_then_redirect();

        print_test_result(failed);
        $finish;
    end
endmodule