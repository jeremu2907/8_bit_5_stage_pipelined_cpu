package utils;

task automatic is_equal_8b(input logic[7:0] val, input logic[7:0] expected, inout logic failed);
    if(val !== expected) begin
        $error("val=%b expected=%b", val, expected);
        failed = 1;
    end else begin
        $display("val=%b expected=%b", val, expected);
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