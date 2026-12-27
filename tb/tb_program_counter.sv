`timescale 1ns/1ps

module tb_program_counter;
    import utils::*;

    logic   clk = 0,
            reset,
            hold,
            redirect;
    logic [7:0] target,
                pc;
    
    logic failed = 0;

    `include "clock_tasks.svh"

    program_counter pc0(.clk(clk),
                        .reset(reset),
                        .hold(hold),
                        .redirect(redirect),
                        .target(target),
                        .pc(pc));

    always #5 clk = ~clk;

    task is_pc_equal(input [7:0] value);
        is_equal_8b(pc, value, failed);
    endtask

    task clear_flags;
        reset = 0;
        hold = 0;
        redirect = 0;
    endtask

    task prepare_to_redirect(input [7:0] val);
        redirect = 1;
        target = val;
    endtask

    task prepare_to_reset();
        reset = 1;
    endtask;

    task on_reset_simple;
        print_test("On reset simple clear pc");
        @(negedge clk);
        clear_flags();
        prepare_to_redirect(12);
        wait_for_update();
        is_pc_equal(12);

        reset = 1;
        @(posedge clk);
        @(negedge clk);
        is_pc_equal(0);
    endtask

    task on_redirect_simple;
        print_test("On redirect simple updates pc to target");
        @(negedge clk);
        prepare_to_reset();
        wait_for_update();
        is_pc_equal(0);

        clear_flags();
        prepare_to_redirect(8);
        wait_for_update();
        is_pc_equal(8);
    endtask

    task on_hold_simple;
        print_test("On hold simple keeps current pc");
        @(negedge clk);
        clear_flags();
        prepare_to_redirect(7);
        wait_for_update();
        is_pc_equal(7);

        hold = 1;
        wait_for_update();
        is_pc_equal(7);

        clear_flags();
        wait_for_update();
        is_pc_equal(7 + 1);
    endtask;

    task on_redirect_while_hold;
        print_test("Redirects trump holds");
        @(negedge clk);
        clear_flags();
        wait_for_update();

        prepare_to_redirect(10);
        wait_for_update();
        is_pc_equal(10);

        clear_flags();
        hold = 1;
        wait_for_update();
        is_pc_equal(10);

        prepare_to_redirect(2);
        wait_for_update();
        is_pc_equal(2);
    endtask;

    task on_reset_while_redirect;
        print_test("Resets trump redirects");
        @(negedge clk);
        clear_flags();
        prepare_to_redirect(25);
        wait_for_update();
        is_pc_equal(25);

        redirect = 1;
        reset = 1;
        wait_for_update();
        is_pc_equal(0);
    endtask;

    task on_increments;
        print_test("Increments pc until it wraps FF -> 00");
        clear_flags();
        reset = 1;
        wait_for_update();
        is_pc_equal(0);
        reset = 0;
        
        for(int i = 1; i <= 9'b1_0000_0000; i = i + 1) begin
            wait_for_update();
            is_pc_equal(i % (9'b0_1111_1111 + 1));
        end
    endtask

    initial begin
        on_reset_simple();
        on_redirect_simple();
        on_hold_simple();
        
        on_redirect_while_hold();
        on_reset_while_redirect();
        on_increments();

        print_test_result(failed);
        $finish;
    end

endmodule