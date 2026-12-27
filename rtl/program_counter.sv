module program_counter(
    input logic clk,
                reset,
                hold,
                redirect,
    input logic [7:0] target,
    output logic [7:0] pc);

    logic [7:0] pc_q;
    assign pc = pc_q;

    always_ff @(posedge clk) begin
        if(reset) begin
            pc_q <= 8'b0000_0000;
        end
        else if(redirect) begin
            pc_q <= target;
        end
        else if(!hold) begin
            pc_q <= pc_q + 1;
        end
    end

endmodule