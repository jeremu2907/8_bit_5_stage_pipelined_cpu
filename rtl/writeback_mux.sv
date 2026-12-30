module writeback_mux(
    input logic [1:0] wb_sel,
    input logic [7:0] alu,
                      imm,
                      mem,
    output logic [7:0] data
);
    always_comb begin
        case(wb_sel)
            2'b00: data = 0;
            2'b01: data = alu;
            2'b10: data = imm;
            2'b11: data = mem;
        endcase
    end
endmodule