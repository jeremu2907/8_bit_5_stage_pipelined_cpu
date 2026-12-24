`timescale 1ns/1ps

module tb_reg_file;
    localparam int REGISTER_FILE_CAPACITY = 8;

    logic   clk = 0,
            reset,
            write_en,
            failed = 0;
    logic [2:0] read_addr_a,
                read_addr_b,
                write_addr;
    logic [7:0] write_data,
                read_data_a,
                read_data_b,
                read_data_a_expected,
                read_data_b_expected;

    reg_file rf0(   .clk(clk),
                    .reset(reset),
                    .write_en(write_en),
                    .read_addr_a(read_addr_a),
                    .read_addr_b(read_addr_b),
                    .write_addr(write_addr),
                    .write_data(write_data),
                    .read_data_a(read_data_a),
                    .read_data_b(read_data_b));

    always #5 clk = ~clk;

    function void is_equal(input logic[7:0] val, input logic[7:0] expected);
        if(val !== expected) begin
            $error("val=%b expected=%b", val, expected);
            failed = 1;
        end else begin
            $display("val=%b expected=%b", val, expected);
        end
    endfunction

    function automatic string generate_underline(int len);
        string out = "";

        for(int i = 0; i < len; i = i + 1) begin
            out = {out, "_"};
        end

        return out;
    endfunction

    function void print_test(string test_name);
        $display("\n\nTEST: %s\n%s", test_name, generate_underline(test_name.len() + 6));
    endfunction

    task prepare_write_to_addr(logic [2:0] addr, logic [7:0] data);
        write_en = 1;
        write_addr = addr;
        write_data = data;
    endtask

    initial begin
         print_test("Resetting");
        @(negedge clk);
        reset = 1;
        write_en = 0;
        @(posedge clk);
        @(negedge clk);
        reset = 0;
        for (int i = 0; i < REGISTER_FILE_CAPACITY; i++) begin
            read_addr_a = i[2:0];
            read_addr_b = i[2:0];

            #1;

            is_equal(read_data_a, 0);
            is_equal(read_data_b, 0);
        end

        print_test("Write then read R0");
        @(negedge clk);
        reset = 0;
        prepare_write_to_addr('d0, 8'b1010_0101);
        read_data_a_expected = write_data;
        read_addr_a = write_addr;
        #1;
        is_equal(read_data_a, 0);
        @(posedge clk);
        @(negedge clk);
        is_equal(read_data_a, read_data_a_expected);

        print_test("Write then read R0");
        @(negedge clk);
        reset = 0;
        prepare_write_to_addr('d7, 8'b1010_0101);
        read_data_a_expected = write_data;
        read_addr_a = write_addr;
        #1;
        is_equal(read_data_a, 0);
        @(posedge clk);
        @(negedge clk);
        is_equal(read_data_a, read_data_a_expected);

        print_test("Fill all eight registers with distinct nonzero values and read them back");
        @(negedge clk);
        reset = 0;
        for(int i = 0; i < REGISTER_FILE_CAPACITY; i = i + 1) begin
            prepare_write_to_addr(i, 8'hA0 + i);
            read_data_a_expected = write_data;
            read_addr_a = write_addr;
            @(posedge clk);
            @(negedge clk);
            is_equal(read_data_a, read_data_a_expected);
        end

        print_test("Simul reg read");
        @(negedge clk);
        reset = 0;
        prepare_write_to_addr(7, 8'b0110_1000);
        read_data_a_expected = write_data;
        @(posedge clk);
        @(negedge clk);
        prepare_write_to_addr(5, ~write_data);
        read_data_b_expected = write_data;
        @(posedge clk);
        read_addr_a = 7;
        read_addr_b = 5;
        #1;
        is_equal(read_data_a, read_data_a_expected);
        is_equal(read_data_b, read_data_b_expected);

        print_test("Same reg on diff ports");
        @(negedge clk);
        reset = 0;
        prepare_write_to_addr(7, 8'b0110_1000);
        read_data_a_expected = write_data;
        read_data_b_expected = write_data;
        @(posedge clk);
        read_addr_a = 7;
        read_addr_b = 7;
        #1;
        is_equal(read_data_a, read_data_a_expected);
        is_equal(read_data_b, read_data_b_expected);

        print_test("Disabling write maintains old value");
        @(negedge clk);
        reset = 0;
        prepare_write_to_addr(7, 8'b0110_1000);
        read_data_a_expected = write_data;
        read_addr_a = write_addr;
        @(posedge clk);
        @(negedge clk);
        is_equal(read_data_a, read_data_a_expected);
        write_en = 0;
        write_data = 8'b1111_1111;
        @(posedge clk);
        @(negedge clk);
        is_equal(read_data_a, read_data_a_expected);

        print_test("Overwrite existing value");
        @(negedge clk);
        reset = 0;
        prepare_write_to_addr(7, 8'b0110_1000);
        read_data_a_expected = write_data;
        read_addr_a = 7;
        @(posedge clk);
        @(negedge clk);
        is_equal(read_data_a, read_data_a_expected);
        prepare_write_to_addr(7, 8'b1111_1111);
        read_data_a_expected = write_data;
        @(posedge clk);
        @(negedge clk);
        is_equal(read_data_a, read_data_a_expected);

        print_test("Verify not writing to wrong register");
        @(negedge clk);
        reset = 0;
        for(int i = 0; i < REGISTER_FILE_CAPACITY; i = i + 1) begin
            prepare_write_to_addr(i, 8'hA0);
            read_data_a_expected = write_data;
            read_addr_a = write_addr;
            @(posedge clk);
            @(negedge clk);
            is_equal(read_data_a, read_data_a_expected);
        end
        prepare_write_to_addr(0, 8'hFF);
        read_addr_a = write_addr;
        read_data_a_expected = write_data;
        @(posedge clk);
        @(negedge clk);
        is_equal(read_data_a, read_data_a_expected);
        for(int i = 1; i < REGISTER_FILE_CAPACITY; i = i + 1) begin
            read_data_b_expected = 8'hA0;
            read_addr_b = i;
            #1;
            is_equal(read_data_b, read_data_b_expected);
        end

        print_test("Reset wins on assert reset AND write_en");
        // Inheriting non zero registers from
        //      "Verify not writing to wrong register"
        @(negedge clk);
        reset = 1;
        write_en = 1;
        prepare_write_to_addr(1, 8'hFF);
        @(posedge clk);
        @(negedge clk);
        for(int i = 0; i < REGISTER_FILE_CAPACITY - 1; i = i + 2) begin
            read_addr_a = i;
            read_addr_b = i + 1;
            #1;
            is_equal(read_data_a, 0);
            is_equal(read_data_b, 0);
        end

        print_test("Swapping address within a clk cycle");
        @(negedge clk);
        reset = 0;
        read_addr_a = 0;
        read_addr_b = 2;
        read_data_a_expected = 8'hA0;
        read_data_b_expected = 8'hAB;
        prepare_write_to_addr(0, 8'hA0);
        @(posedge clk);
        @(negedge clk);
        prepare_write_to_addr(2, 8'hAB);
        @(posedge clk);
        @(negedge clk);
        @(posedge clk);
        #1
        is_equal(read_data_a, read_data_a_expected);
        is_equal(read_data_b, read_data_b_expected);
        read_addr_a = 2;
        read_addr_b = 0;
        #1;
        is_equal(read_data_a, read_data_b_expected);
        is_equal(read_data_b, read_data_a_expected);

        print_test("Verify current value before rising edge");
        @(negedge clk);
        prepare_write_to_addr(3, 10);
        read_data_a_expected = 10;
        read_data_b_expected = 25;
        read_addr_a = 3;
        @(posedge clk);
        @(negedge clk);
        prepare_write_to_addr(3, 25);
        is_equal(read_data_a, read_data_a_expected);
        @(posedge clk);
        @(negedge clk);
        is_equal(read_data_a, read_data_b_expected);

        print_test("Verify neg edge does not commit write");
        @(negedge clk);
        prepare_write_to_addr(0, 12);
        read_addr_a = 0;
        read_data_a_expected = 12;
        read_data_b_expected = 25;
        @(posedge clk);
        #1;
        prepare_write_to_addr(0, 25);
        @(negedge clk);
        #1;
        is_equal(read_data_a, read_data_a_expected);
        @(posedge clk);
        #1;
        is_equal(read_data_a, read_data_b_expected);

        print_test("Data persist when reset = 1 between posedge");
        @(negedge clk);
        prepare_write_to_addr(0, 12);
        read_addr_a = 0;
        read_data_a_expected = 12;
        @(posedge clk);
        #1;
        reset = 1;
        #1;
        is_equal(read_data_a, read_data_a_expected);
        @(negedge clk);
        @(posedge clk);
        #1;
        is_equal(read_data_a, 0);
        @(negedge clk);
        is_equal(read_data_a, 0);

        if(!failed) begin
            $display("\n%s All tests passed %s\n", {8{"*"}}, {8{"*"}});
        end else begin
            $fatal(1, "\n%s Register file tests failed %s\n", {8{"*"}}, {8{"*"}});
        end

        $finish;
    end
endmodule