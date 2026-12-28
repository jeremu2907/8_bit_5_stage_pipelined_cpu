module decoder(
    input logic [15:0] instruction,
    output logic use_rd,
                 use_rs,
                 reg_write_en,
                 flag_write_en,
                 mem_read_en,
                 mem_write_en,
                 halt,
    output logic [1:0] wb_sel,
                       branch_type,
    output logic [2:0] alu_op,
                       rd,
                       rs,
    output logic [7:0] imm,
                       addr,
                       target
);
    assign rd = instruction[11:9];
    assign rs = instruction[7:5];
    assign imm = instruction[7:0];
    assign addr = instruction[7:0];
    assign target = instruction[7:0];

    task automatic enable_alu;
        use_rd = 1;
        use_rs = 1;
        reg_write_en = 1;
        flag_write_en = 1;
        wb_sel = 2'b01;
    endtask

    always_comb begin
        use_rd = 0;
        use_rs = 0;
        reg_write_en = 0;
        flag_write_en = 0;
        mem_read_en = 0;
        mem_write_en = 0;
        halt = 0;
        wb_sel = 0;
        alu_op = 3'b000;
        branch_type = 2'b00;

        case(instruction[15:12])
            4'h0:;
            4'h1: begin // ADD
                alu_op = 3'b000;
                enable_alu();
            end
            4'h2: begin // SUB
                alu_op = 3'b001;
                enable_alu();
            end
            4'h3: begin // AND
                alu_op = 3'b010;
                enable_alu();
            end
            4'h4: begin // OR
                alu_op = 3'b011;
                enable_alu();
            end
            4'h5: begin // XOR
                alu_op = 3'b100;
                enable_alu();
            end
            4'h6: begin // NOT
                alu_op = 3'b101;
                enable_alu();
                use_rs = 0;
            end
            4'h7: begin // SHL
                alu_op = 3'b110;
                enable_alu();
                use_rs = 0;
            end
            4'h8: begin // SHR
                alu_op = 3'b111;
                enable_alu();
                use_rs = 0;
            end
            4'h9: begin // LDI
                reg_write_en = 1;
                wb_sel = 2'b10;
            end
            4'hA: begin // LD
                reg_write_en = 1;
                mem_read_en = 1;
                wb_sel = 2'b11;
            end
            4'hB: begin // ST
                mem_write_en = 1;
                use_rd = 1;
            end
            4'hC: begin // JMP
                branch_type = 2'b01;
            end
            4'hD: begin // JZ
                branch_type = 2'b10;
            end
            4'hE: begin // JC
                branch_type = 2'b11;
            end
            4'hF: begin // HALT
                halt = 1;
            end
        endcase
    end
endmodule