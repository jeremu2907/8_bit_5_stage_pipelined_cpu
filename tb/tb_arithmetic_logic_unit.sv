module tb_arithmetic_logic_unit;
    logic [7:0] a;
    logic [7:0] b;
    logic [2:0] op;

    logic [7:0] result;
    logic zero;
    logic carry;
    logic negative;
    logic overflow;

    logic [7:0] result_expected;
    logic       carry_expected;
    logic       zero_expected;
    logic       overflow_expected;
    logic       negative_expected;

    bit pass = 1;

    arithmetic_logic_unit a0(.a(a),
                             .b(b),
                             .op(op),
                             .result(result),
                             .zero(zero),
                             .carry(carry),
                             .negative(negative),
                             .overflow(overflow));

    task check;
        begin
            if(result !== result_expected ||
               carry !== carry_expected ||
               zero !== zero_expected ||
               overflow !== overflow_expected ||
               negative !== negative_expected)
            begin
                pass = 0;
                $error("a=%b b=%b op=%b result_expected=%d result=%d carry_expected=%b carry=%b zero_expected=%b zero=%b overflow_expected=%b overflow=%b negative_expected=%b negative=%b",
                    a,
                    b,
                    op,
                    result_expected,
                    result,
                    carry_expected,
                    carry,
                    zero_expected,
                    zero,
                    overflow_expected,
                    overflow,
                    negative_expected,
                    negative);
            end
        end
    endtask

    task reset;
        begin
            result_expected = 0;
            carry_expected = 0;
            zero_expected = 0;
            overflow_expected = 0;
            negative_expected = 0;
        end
    endtask
    
    initial begin
        reset();
        a = 8'd5;
        b = 8'd3;
        op = 3'b000;
        result_expected = 8;
        #1; check();

        reset();
        a = 8'd255;
        b = 8'd1;
        op = 3'b000;
        carry_expected = 1;
        zero_expected = 1;
        #1; check();

        reset();
        a = 8'b0;
        b = 8'b0;
        op = 3'b000;
        zero_expected = 1;
        #1; check();

        reset();
        a = 8'd127;
        b = 8'd1;
        op = 3'b000;
        result_expected = 128;
        negative_expected = 1;
        overflow_expected = 1;
        #1; check();

        reset();
        a = 8'd128;
        b = 8'd128;
        op = 3'b000;
        carry_expected = 1;
        zero_expected = 1;
        overflow_expected = 1;
        #1; check();

        reset();
        a = 8'd10;
        b = 8'd3;
        op = 3'b001;
        result_expected = 7;
        #1; check();

        reset();
        a = 8'd0;
        b = 8'd1;
        op = 3'b001;
        result_expected = 255;
        negative_expected = 1;
        carry_expected = 1;
        #1; check();

        reset();
        a = 8'd10;
        b = 8'd10;
        op = 3'b001;
        zero_expected = 1;
        #1; check();

        reset();
        a = 8'd128;
        b = 8'd1;
        op = 3'b001;
        result_expected = 127;
        overflow_expected = 1;
        #1; check();

        reset();
        a = 8'd12;
        b = 8'd10;
        op = 3'b010;
        result_expected = 8;
        #1; check();

        reset();
        a = 8'd12;
        b = 8'd10;
        op = 3'b011;
        result_expected = 14;
        #1; check();

        reset();
        a = 8'd12;
        b = 8'd10;
        op = 3'b100;
        result_expected = 6;
        #1; check();

        reset();
        a = 8'b1111_1111;
        b = 'x;
        op = 3'b101;
        zero_expected = 1;
        #1; check();

        reset();
        a = 8'b0000_0001;
        b = 'x;
        op = 3'b110;
        result_expected = 8'b0000_0010;
        #1; check();

        reset();
        a = 8'b1000_0001;
        b = 'x;
        op = 3'b110;
        result_expected = 8'b0000_0010;
        #1; check();

        reset();
        a = 8'b0000_0010;
        b = 'x;
        op = 3'b111;
        result_expected = 8'b0000_0001;
        #1; check();

        reset();
        a = 8'b1000_0001;
        b = 'x;
        op = 3'b111;
        result_expected = 8'b0100_0000;
        #1; check();

        if(pass)
        begin
            $display("All tests passed");
        end
        else
        begin
            $fatal(1, "ALU test failed");
        end
    end

endmodule