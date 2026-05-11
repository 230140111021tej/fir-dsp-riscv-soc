`timescale 1ns/1ps

module tb_soc_top;

reg clk;
reg rst;

soc_top dut (
    .clk(clk),
    .rst(rst)
);

initial clk = 0;
always #5 clk = ~clk;

initial begin

    $dumpfile("sim/waves/soc.vcd");
    $dumpvars(0, tb_soc_top);

    rst = 1;

    #100;

    rst = 0;

    #1000;

    $finish;

end

endmodule
