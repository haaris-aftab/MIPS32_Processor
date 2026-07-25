module imem(
    input  [5:0]  a,
    output [31:0] rd
);
    reg [31:0] RAM[63:0]; // 64-word memory

    initial begin
        $readmemh("memfile.dat", RAM); // Load hex machine code
    end

    assign rd = RAM[a]; // Word aligned
endmodule
