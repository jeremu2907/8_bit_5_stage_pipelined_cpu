typedef struct packed {
    logic [7:0]     pc;
    logic           valid;
    logic [15:0]    instruction;
} payload_header_t;

typedef struct packed {
    payload_header_t  header;
} payload_ifid_t;

typedef struct packed {
    payload_header_t  header;
    logic           use_rd,
                    use_rs,
                    reg_write_en,
                    flag_write_en,
                    mem_read_en,
                    mem_write_en,
                    halt;
    logic [1:0]     wb_sel,
                    branch_type;
    logic [2:0]     alu_op,
                    rd,
                    rs;
    logic [7:0]     imm,
                    addr,
                    target,
                    rd_data,
                    rs_data;
} payload_idex_t;

typedef struct packed {
    payload_header_t  header;
    logic           mem_read_en,
                    mem_write_en,
                    reg_write_en,
                    halt;
    logic [1:0]     wb_sel;
    logic [2:0]     write_reg_addr;
    logic [7:0]     alu_result,
                    imm,
                    dmem_addr,
                    store_data;
} payload_exmem_t;

typedef struct packed {
    payload_header_t  header;
    logic           reg_write_en,
                    halt;
    logic [2:0]     write_reg_addr;
    logic [7:0]     wb_data;
} payload_memwb_t;

module pipeline_register #(parameter type PayloadT)(
    input logic clk,
                reset,
                flush,
                hold,
    input PayloadT payload,
    output PayloadT out_payload
);
    PayloadT payload_q;
    assign out_payload = payload_q;

    always_ff @(posedge clk) begin
        if(reset || flush) begin
            payload_q.header.valid <= 1'b0;
        end
        else if(!hold) begin
            payload_q <= payload;
        end
    end

endmodule