module data_memory(
    input logic clk,
                write_en,
    input logic [7:0] addr,
                      write_data,
    output logic [7:0] read_data
);
    logic [7:0] data_q [0:255];
    assign read_data = data_q[addr];

    always_ff @(posedge clk) begin
        if(write_en) begin
            data_q[addr] <= write_data;
        end
    end

endmodule