module register_file (
    input  logic       clk,
                       reset,
                       write_en,
    input  logic [2:0] read_addr_a,
                       read_addr_b,
                       write_addr,
    input  logic [7:0] write_data,
    output logic [7:0] read_data_a,
                       read_data_b
);
    logic [7:0] registers [0:7];

    assign read_data_a = registers[read_addr_a];
    assign read_data_b = registers[read_addr_b];

    always_ff @(posedge clk) begin
        if(reset) begin
            for(int i = 0 ; i < 8; i = i + 1) begin
                registers[i] <= 8'b0;
            end
        end
        else if(write_en) begin
            registers[write_addr] <= write_data;
        end
    end
endmodule