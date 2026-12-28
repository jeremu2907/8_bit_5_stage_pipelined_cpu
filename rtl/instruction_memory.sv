module instruction_memory(
    input logic [7:0] addr,
    output logic [15:0] instruction
);
    logic [15:0] instructions_q [0:255];
    assign instruction = instructions_q[addr];

endmodule