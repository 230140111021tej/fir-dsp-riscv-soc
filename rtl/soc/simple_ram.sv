module simple_ram (

    input clk,

    input        mem_valid,
    input [31:0] mem_addr,
    input [31:0] mem_wdata,
    input [3:0]  mem_wstrb,

    output reg [31:0] mem_rdata
);

reg [31:0] memory [0:255];
initial begin

    integer i;

    for (i=0; i<256; i=i+1)
        memory[i] = 32'h00000013;

    // ------------------------------------------------
    // PROGRAM
    // ------------------------------------------------

    // lui x1,0x40000
    memory[0] = 32'h400000B7;

    // addi x2,x0,1
    memory[1] = 32'h00100113;

    // sw x2,16(x1)
    memory[2] = 32'h0020A823;

    // sw x2,20(x1)
    memory[3] = 32'h0020AA23;

    // addi x3,x0,100
    memory[4] = 32'h06400193;

    // sw x3,0(x1)
    memory[5] = 32'h0030A023;

    // lw x4,8(x1)
memory[6] = 32'h0080A203;

// lw x5,12(x1)
memory[7] = 32'h00C0A283;

// endless loop
memory[8] = 32'h0000006F;
end
// --------------------------------------------------
// READ
// --------------------------------------------------

always @(posedge clk) begin

    if (mem_valid)
        mem_rdata <= memory[mem_addr[31:2]];

end

// --------------------------------------------------
// WRITE
// --------------------------------------------------

always @(posedge clk) begin

    if (mem_valid && |mem_wstrb)
        memory[mem_addr[31:2]] <= mem_wdata;

end

endmodule
