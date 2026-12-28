package utils;

task automatic is_equal(input logic[31:0] val, input logic[31:0] expected, inout logic failed);
    if(val !== expected) begin
        $error("val=%h_%h_%h_%h expected=%h_%h_%h_%h", val[31:24], val[23:16], val[15:8], val[7:0], expected[31:24], expected[23:16], expected[15:8], expected[7:0]);
        failed = 1;
    end
endtask

task automatic is_equal_b128(input logic[127:0] val, input logic[127:0] expected, inout logic failed);
    if(val !== expected) begin
        $error("val=\t\t%h\nexpected=\t%h", val, expected);
        failed = 1;
    end
endtask

function automatic string generate_underline(int len);
    string out = "";

    for(int i = 0; i < len; i = i + 1) begin
        out = {out, "_"};
    end

    return out;
endfunction

function void print_test(string test_name);
    $display("\n\nTEST: %s\n%s", test_name, generate_underline(test_name.len() + 6));
endfunction

function void print_test_result(input logic failed);
    if(!failed) begin
        $display("\n%s All tests passed %s\n", {8{"*"}}, {8{"*"}});
    end else begin
        $fatal(1, "\n%s Some tests failed %s\n", {8{"*"}}, {8{"*"}});
    end
endfunction

endpackage