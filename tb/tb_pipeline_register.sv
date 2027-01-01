`timescale 1ns/1ps

module tb_pipeline_register;
    import utils::*;

    logic clk = 0,
          reset = 0,

          flush_ifid = 0,
          hold_ifid = 0,

          flush_idex = 0,
          hold_idex = 0,

          flush_exmem = 0,
          hold_exmem = 0,

          flush_memwb = 0,
          hold_memwb = 0;

    payload_ifid_t payload_ifid = '0;
    payload_idex_t payload_idex = '0;
    payload_exmem_t payload_exmem = '0;
    payload_memwb_t payload_memwb = '0;

    payload_ifid_t payload_ifid_output;
    payload_idex_t payload_idex_output;
    payload_exmem_t payload_exmem_output;
    payload_memwb_t payload_memwb_output;

    pipeline_register #(.PayloadT(payload_ifid_t)) ifid (
        .clk(clk),
        .reset(reset),
        .flush(flush_ifid),
        .hold(hold_ifid),
        .payload(payload_ifid),
        .out_payload(payload_ifid_output)
    );

    pipeline_register #(.PayloadT(payload_idex_t)) idex (
        .clk(clk),
        .reset(reset),
        .flush(flush_idex),
        .hold(hold_idex),
        .payload(payload_idex),
        .out_payload(payload_idex_output)
    );

    pipeline_register #(.PayloadT(payload_exmem_t)) exmem (
        .clk(clk),
        .reset(reset),
        .flush(flush_exmem),
        .hold(hold_exmem),
        .payload(payload_exmem),
        .out_payload(payload_exmem_output)
    );

    pipeline_register #(.PayloadT(payload_memwb_t)) memwb (
        .clk(clk),
        .reset(reset),
        .flush(flush_memwb),
        .hold(hold_memwb),
        .payload(payload_memwb),
        .out_payload(payload_memwb_output)
    );

    logic failed = 0;

    `include "clock_tasks.svh"

    always #5 clk = ~clk;

    task automatic reset_regs;
        reset  = 1;

        wait_for_update();

        reset  = 0;

        hold_ifid  = 0;
        hold_idex  = 0;
        hold_exmem = 0;
        hold_memwb = 0;

        flush_ifid  = 0;
        flush_idex  = 0;
        flush_exmem = 0;
        flush_memwb = 0;

        payload_ifid = '0;
    endtask;

    always_comb begin
        payload_idex  = '0;
        payload_exmem = '0;
        payload_memwb = '0;

        payload_idex.header = payload_ifid_output.header;
        payload_exmem.header = payload_idex_output.header;
        payload_memwb.header = payload_exmem_output.header;
    end

    task automatic test_simple_shift;
        logic [7:0] pc_0 = 8'd2;
        logic [15:0] instruction_0 = 16'h1020;
        logic [7:0] pc_1 = 8'd3;
        logic [15:0] instruction_1 = 16'h9214;

        payload_idex_t payload_idex_prev;

        payload_header_t header;
        header.pc = pc_0;
        header.valid = 1'b1;
        header.instruction = instruction_0;
        
        print_test("Simple register shift");
        @(negedge clk);
        reset_regs();

        payload_ifid.header = header;
        wait_for_update();
        is_equal(payload_ifid_output.header, payload_ifid.header, failed);
        is_equal(payload_idex.header, payload_ifid.header, failed);
        is_equal(payload_idex_output.header.valid, 0, failed);

        payload_idex_prev = payload_idex;
        header.pc = pc_1;
        header.valid = 1'b1;
        header.instruction = instruction_1;
        payload_ifid.header = header;
        wait_for_update();
        is_equal(payload_ifid_output.header, payload_ifid.header, failed);
        is_equal(payload_idex_output.header, payload_idex_prev.header, failed);

        payload_idex_prev = payload_idex;
        flush_ifid = 1;
        wait_for_update();
        is_equal(payload_idex_prev.header.pc, pc_1, failed);
        is_equal(payload_idex_prev.header.instruction, instruction_1, failed);
        is_equal(payload_idex_prev.header.valid, 1, failed);
        is_equal(payload_ifid_output.header.valid, 0, failed);
        is_equal(payload_idex_output.header, payload_idex_prev.header, failed);
    endtask

    task automatic test_all_regs_propagation;
        logic [7:0] pc_0 = 8'd2;
        logic [15:0] instruction_0 = 16'h1020;

        print_test("Simple testing header propagates to all four registers");
        @(negedge clk);
        reset_regs();
        payload_ifid.header.pc = pc_0;
        payload_ifid.header.instruction = instruction_0;
        payload_ifid.header.valid = 1;

        for(int i = 0; i < 5; i = i + 1) begin
            wait_for_update();
            is_equal(payload_ifid_output.header.valid, i == 0, failed);
            is_equal(payload_idex_output.header.valid, i == 1, failed);
            is_equal(payload_exmem_output.header.valid, i == 2, failed);
            is_equal(payload_memwb_output.header.valid, i == 3, failed);

            case(i)
                0: begin
                    is_equal(payload_ifid_output.header.instruction, instruction_0, failed);
                    is_equal(payload_ifid_output.header.pc, pc_0, failed);
                end
                1: begin
                    is_equal(payload_idex_output.header.instruction, instruction_0, failed);
                    is_equal(payload_idex_output.header.pc, pc_0, failed);
                end
                2: begin
                    is_equal(payload_exmem_output.header.instruction, instruction_0, failed);
                    is_equal(payload_exmem_output.header.pc, pc_0, failed);
                end
                3: begin
                    is_equal(payload_memwb_output.header.instruction, instruction_0, failed);
                    is_equal(payload_memwb_output.header.pc, pc_0, failed);
                end
            endcase

            if(i == 0) begin
                payload_ifid.header.valid = 0;
            end;
        end
    endtask

    task automatic reset_all_regs;
        print_test("Test valid values after reseting all regs");
        @(negedge clk);
        payload_ifid.header.valid = 1;
        repeat (4) wait_for_update();
        is_equal(payload_ifid_output.header.valid, 1, failed);
        is_equal(payload_idex_output.header.valid, 1, failed);
        is_equal(payload_exmem_output.header.valid, 1, failed);
        is_equal(payload_memwb_output.header.valid, 1, failed);
        
        @(negedge clk);
        reset_regs();
        is_equal(payload_ifid_output.header.valid, 0, failed);
        is_equal(payload_idex_output.header.valid, 0, failed);
        is_equal(payload_exmem_output.header.valid, 0, failed);
        is_equal(payload_memwb_output.header.valid, 0, failed);
    endtask

    task automatic hold_while_payload_change;
        payload_header_t header;
        payload_header_t header_ignored;

        header.instruction = 16'h9999;
        header.pc = 1;
        header.valid = 1;

        header_ignored.instruction = 16'hFFFF;
        header_ignored.pc = 2;
        header_ignored.valid = 0;

        print_test("Hold prevents internal payload change");
        @(negedge clk);
        reset_regs();
        payload_ifid.header = header;
        wait_for_update();
        is_equal(payload_ifid_output.header, header, failed);

        hold_ifid = 1;
        payload_ifid.header = header_ignored;
        repeat (3) begin
            wait_for_update();
            is_equal(payload_ifid_output.header, header, failed);
        end

        hold_ifid = 0;
        wait_for_update();
        is_equal(payload_ifid_output.header, header_ignored, failed);
    endtask;

    task automatic flush_all_regs;
        print_test("Test valid values after flushing all regs");
        @(negedge clk);
        reset_regs();
        payload_ifid.header.valid = 1;
        repeat (4) wait_for_update();
        is_equal(payload_ifid_output.header.valid, 1, failed);
        is_equal(payload_idex_output.header.valid, 1, failed);
        is_equal(payload_exmem_output.header.valid, 1, failed);
        is_equal(payload_memwb_output.header.valid, 1, failed);

        for(int i = 0; i < 5; i = i + 1) begin
            case(i)
                0: flush_memwb = 1;
                1: flush_exmem = 1;
                2: flush_idex = 1;
                3: flush_ifid = 1;
            endcase

            wait_for_update();

            is_equal(payload_memwb_output.header.valid, i < 0, failed);
            is_equal(payload_exmem_output.header.valid, i < 1, failed);
            is_equal(payload_idex_output.header.valid, i < 2, failed);
            is_equal(payload_ifid_output.header.valid, i < 3, failed);
        end
    endtask

    task automatic flush_trumps_hold;
        payload_header_t header0;
        payload_header_t header1;

        print_test("Flushing trumps holding");
        @(negedge clk);
        reset_regs();
        header0.instruction = 16'h7777;
        header0.pc = 10;
        header0.valid = 1;
        header1.instruction = 16'hFFFF;
        header1.pc = 11;
        header1.valid = 1;

        payload_ifid.header = header0;
        wait_for_update();
        is_equal(payload_ifid_output.header, header0, failed);

        hold_ifid = 1;
        payload_ifid.header = header1;
        repeat(3) begin
            wait_for_update();
            is_equal(payload_ifid_output.header, header0, failed);
        end

        flush_ifid = 1;
        wait_for_update();
        is_equal(payload_ifid_output.header.valid, 0, failed);

        flush_ifid = 0;
        hold_ifid = 0;
        wait_for_update();
        is_equal(payload_ifid_output.header, header1, failed);
    endtask;

    task automatic test_nop_vs_bubble;
        payload_header_t header;
        
        print_test("Testing nop");
        @(negedge clk);

        reset_regs();
        header.instruction = 16'b0;
        header.valid = 1;
        header.pc = 10;
        payload_ifid.header = header;

        for(int i = 0; i < 5; i = i + 1) begin
            wait_for_update();
            if(i == 0) begin
                payload_ifid.header.valid = 0;
            end
            is_equal(payload_memwb_output.header.valid, i == 3, failed);
        end
    endtask


    initial begin
        reset_all_regs();
        test_simple_shift();
        test_all_regs_propagation();
        hold_while_payload_change();
        flush_all_regs();
        flush_trumps_hold();
        test_nop_vs_bubble();

        print_test_result(failed);
        $finish;
    end;
endmodule
