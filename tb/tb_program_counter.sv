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

    task on_reset_simple;
        print_test("On reset simple clear pc");
        @(negedge clk);
        clear_flags();
        prepare_to_redirect(12);
        wait_for_update();
        is_pc_equal(12);

        clear_flags();
        reset = 1;
        @(posedge clk);
        @(negedge clk);
        is_pc_equal(0);
    endtask

    task on_redirect_simple;
        print_test("On redirect simple updates pc to target");
        @(negedge clk);
        clear_flags();
        reset = 1;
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

        clear_flags();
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

        clear_flags();
        redirect = 1;
        reset = 1;
        wait_for_update();
        is_pc_equal(0);
    endtask;

    task on_reset_while_hold;
        print_test("Resets trump holds");
        @(negedge clk);
        clear_flags();
        prepare_to_redirect(25);
        wait_for_update();
        is_pc_equal(25);

        clear_flags();
        hold = 1;
        reset = 1;
        wait_for_update();
        is_pc_equal(0);
    endtask;

    task on_reset_while_redirect_and_hold;
        print_test("Resets trump redirects and holds");
        @(negedge clk);
        clear_flags();
        prepare_to_redirect(25);
        wait_for_update();
        is_pc_equal(25);

        clear_flags();
        hold = 1;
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

    task on_hold_n_cycles;
        print_test("Holding pc for 5 cycles");
        clear_flags();
        prepare_to_redirect(21);
        wait_for_update();
        is_pc_equal(21);

        clear_flags();
        hold = 1;
        for(int i = 0; i < 5; i = i + 1) begin
            wait_for_update();
            is_pc_equal(21);
        end

        clear_flags();
        wait_for_update();
        is_pc_equal(21 + 1);
    endtask

    initial begin
        on_hold_simple();
        on_reset_simple();
        on_redirect_simple();
        
        on_reset_while_hold();
        on_redirect_while_hold();
        on_reset_while_redirect();
        on_reset_while_redirect_and_hold();

        on_increments();
        on_hold_n_cycles();

        print_test_result(failed);
        $finish;
    end

endmodule