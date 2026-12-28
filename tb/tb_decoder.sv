module tb_decoder;
    import utils::*;

    logic [15:0] instruction;
    typedef struct packed {
        logic use_rd,
              use_rs,
              reg_write_en,
              flag_write_en,
              mem_read_en,
              mem_write_en,
              halt;
        logic [1:0] wb_sel,
                    branch_type;
        logic [2:0] alu_op,
                    rd,
                    rs;
        logic [7:0] imm,
                    addr,
                    target;
    } params_t;

    logic failed = 0;

    params_t params;
    decoder d0(.instruction(instruction),
               .use_rd(params.use_rd),
               .use_rs(params.use_rs),
               .reg_write_en(params.reg_write_en),
               .flag_write_en(params.flag_write_en),
               .mem_read_en(params.mem_read_en),
               .mem_write_en(params.mem_write_en),
               .halt(params.halt),
               .wb_sel(params.wb_sel),
               .branch_type(params.branch_type),
               .alu_op(params.alu_op),
               .rd(params.rd),
               .rs(params.rs),
               .imm(params.imm),
               .addr(params.addr),
               .target(params.target));
    
    task automatic generate_expected(input logic [15:0] instruction_v,
                                     input params_t params_v);
        logic [3:0] opcode = instruction_v[15:12];
        params_t params_expected = '0;

        params_expected.rd = instruction_v[11:9];
        params_expected.rs = instruction_v[7:5];
        params_expected.imm = instruction_v[7:0];
        params_expected.addr = instruction_v[7:0];
        params_expected.target = instruction_v[7:0];

        params_expected.use_rd = (opcode == 4'hB || (opcode > 0 && opcode <= 4'h8));
        params_expected.use_rs = (opcode > 0 && opcode <= 4'h5);
        params_expected.reg_write_en = (opcode > 0 && opcode <= 4'hA);
        params_expected.flag_write_en = (opcode > 0 && opcode <= 4'h8);
        params_expected.mem_read_en = opcode == 4'hA;
        params_expected.mem_write_en = opcode == 4'hB;
        params_expected.halt = opcode == 4'hF;

        if(opcode > 0 && opcode <= 4'h8) begin
            params_expected.wb_sel = 2'b01;
        end
        else if(opcode == 4'h9) begin
            params_expected.wb_sel = 2'b10;
        end
        else if(opcode == 4'hA) begin
            params_expected.wb_sel = 2'b11;
        end
        else begin
            params_expected.wb_sel = 0;
        end

        if(opcode > 0 && opcode <= 4'h8) begin
            params_expected.alu_op = opcode[2:0] - 3'b001;
        end
        else begin
            params_expected.alu_op = 0;
        end

        if(opcode == 4'hC) begin
            params_expected.branch_type = 2'b01;
        end
        else if(opcode == 4'hD) begin
            params_expected.branch_type = 2'b10;
        end
        else if(opcode == 4'hE) begin
            params_expected.branch_type = 2'b11;
        end
        else begin
            params_expected.branch_type = 0;
        end

        is_equal_b128(params_v, params_expected, failed);
    endtask

    task automatic exhaustive_test;
        for(int i = 0; i < 2**$bits(instruction); i = i + 1) begin
            instruction = i;
            #1;
            generate_expected(instruction, params);
        end
    endtask

    initial begin
        exhaustive_test();

        print_test_result(failed);
        $finish;
    end
endmodule