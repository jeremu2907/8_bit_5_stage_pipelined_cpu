`timescale 1ns/1ps

module tb_data_memory;
    import utils::*;

    logic clk = 0,
          write_en = 0;
    logic [7:0] addr,
                write_data,
                read_data;

    logic failed = 0;

    data_memory dm0(.clk(clk),
                    .write_en(write_en),
                    .addr(addr),
                    .write_data(write_data),
                    .read_data(read_data));

    `include "clock_tasks.svh"

    always #5 clk = ~clk;

    task automatic is_read_data(input logic [7:0] val);
        is_equal(read_data, val, failed);
    endtask;

    task automatic test_write_read;
        @(negedge clk);
        print_test("Test writing to data cells then read it");
        write_en = 1;
        for(int i = 0; i < 256; i = i + 1) begin
            write_data = 8'hF8 ^ i;
            addr = i;
            wait_for_update();
            is_read_data(8'hF8 ^ i);
        end

        // disabling write maintains current data
        @(negedge clk);
        write_en = 0;
        for(int i = 0; i < 256; i = i + 1) begin
            write_data = 0;
            addr = i;
            wait_for_update();
            is_read_data(8'hF8 ^ i);
        end

        // Reverse-order read back
        for(int i = 255; i >= 0; i = i - 1) begin
            addr = i;
            #1;
            is_read_data(8'hF8 ^ i);
        end
    endtask

    task automatic test_write_on_rising_edge;
        print_test("Test writing only on rising edge");
        write_en = 1;
        for(int i = 0; i < 256; i = i + 1) begin
            @(negedge clk);
            write_data = i;
            addr = i;
            wait_for_update();
            is_read_data(i);

            @(posedge clk);
            #1;
            write_data = i - 1;
            #1;
            is_read_data(i);
            @(negedge clk);
            #1;
            is_read_data(i);

            wait_for_update();
            is_read_data(i - 1);
        end
    endtask

    initial begin
        test_write_read();
        test_write_on_rising_edge();

        print_test_result(failed);
        $finish;
    end
endmodule