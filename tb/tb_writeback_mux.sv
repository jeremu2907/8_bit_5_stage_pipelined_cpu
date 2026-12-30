module tb_writeback_mux;
    import utils::*;

    logic [1:0] wb_sel;
    logic [7:0] alu,
                imm,
                mem,
                data;
    logic failed = 0;

    writeback_mux wb_mux0(.wb_sel(wb_sel),
                          .alu(alu),
                          .imm(imm),
                          .mem(mem),
                          .data(data));

    task automatic is_sel_data(input logic [1:0] sel, input logic [7:0] val);
        for(int i = 0; i < 4; i = i + 1) begin
            wb_sel = i;
            #1;
            if(i == sel) begin
                is_equal(data, val, failed);
            end
            else begin
                is_equal(data, 0, failed);
            end
        end
    endtask

    task automatic test_alu;
        print_test("Testing sel alu");
        imm = 0;
        mem = 0;
        for(int i = 0; i < 2 ** 8; i = i + 1) begin
            alu = i;
            #1;
            is_sel_data(2'b01, i);
        end
    endtask

    task automatic test_imm;
        print_test("Testing sel imm");
        alu = 0;
        mem = 0;
        for(int i = 0; i < 2 ** 8; i = i + 1) begin
            imm = i;
            #1;
            is_sel_data(2'b10, i);
        end
    endtask

    task automatic test_mem;
        print_test("Testing sel mem");
        alu = 0;
        imm = 0;
        for(int i = 0; i < 2 ** 8; i = i + 1) begin
            mem = i;
            #1;
            is_sel_data(2'b11, i);
        end
    endtask

    task automatic test_all;
        print_test("Testing sel all");
        alu = 10;
        imm = 20;
        mem = 30;

        wb_sel = 2'b00;
        #1;
        is_equal(data, 0, failed);

        wb_sel = 2'b01;
        #1;
        is_equal(data, alu, failed);

        wb_sel = 2'b10;
        #1;
        is_equal(data, imm, failed);

        wb_sel = 2'b11;
        #1;
        is_equal(data, mem, failed);
    endtask

    initial begin
        test_alu();
        test_imm();
        test_mem();
        test_all();

        print_test_result(failed);
        $finish;
    end
endmodule