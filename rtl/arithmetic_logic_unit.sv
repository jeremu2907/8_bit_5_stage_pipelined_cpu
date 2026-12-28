module arithmetic_logic_unit (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [2:0] op,

    output logic [7:0] result,
    output logic zero,
    output logic carry,
    output logic negative,
    output logic overflow
);
    assign negative = result[7];
    assign zero = result == 8'b0;

    always_comb begin
        carry = 1'b0;
        overflow = 1'b0;

        case(op)
            3'b000: begin   // ADD
                {carry, result} = a + b;
                overflow = (a[7] == b[7]) && (a[7] != result[7]);
            end
            3'b001: begin   // SUB
                {carry, result} = a - b;
                overflow = (a[7] != b[7]) && (result[7] != a[7]);
            end
            3'b010: result = a & b; // AND
            3'b011: result = a | b; // OR
            3'b100: result = a ^ b; // XOR
            3'b101: result = ~a;    // NOT
            3'b110: result = a << 1;// SHL
            3'b111: result = a >> 1;// SHR
        endcase
    end

endmodule