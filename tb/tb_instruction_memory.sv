module tb_instruction_memory;
    import utils::*;

    logic [7:0] addr;
    logic [15:0] instruction;
    logic failed = 0;

    instruction_memory imem0(.addr(addr),
                             .instruction(instruction));

    task automatic is_instruction_equal(logic [15:0] value);
        is_equal(instruction, value, failed);
    endtask

    task automatic check_loaded_instructions;
        print_test("Check loaded instructions");
        addr = 2;
        #1;
        is_instruction_equal(16'h1020);

        addr = 0;
        #1;
        is_instruction_equal(16'h900A);

        addr = 4;
        #1;
        is_instruction_equal(16'hF000);
    endtask

    task automatic load_rom;
        $readmemh("programs/sums.hex", imem0.instructions_q);
    endtask

    initial begin
        load_rom();
        check_loaded_instructions();

        print_test_result(failed);
        $finish;
    end
endmodule