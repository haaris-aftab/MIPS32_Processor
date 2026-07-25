module mips(
    input         clk, reset,
    output [31:0] pc,
    input  [31:0] instr,
    output        memwrite,
    output [31:0] aluout, writedata,
    input  [31:0] readdata
);
    wire       memtoreg, branch, alusrc, regdst, regwrite, jump, zero;
    wire [2:0] alucontrol;

    controller c(instr[31:26], instr[5:0], memtoreg, memwrite, branch, alusrc, regdst, regwrite, jump, alucontrol);
    datapath dp(clk, reset, memtoreg, branch, alusrc, regdst, regwrite, jump, alucontrol, zero, pc, instr, aluout, writedata, readdata);
endmodule

module datapath(
    input         clk, reset,
    input         memtoreg, branch, alusrc, regdst, regwrite, jump,
    input  [2:0]  alucontrol,
    output        zero,
    output reg [31:0] pc,
    input  [31:0] instr,
    output [31:0] aluout, writedata,
    input  [31:0] readdata
);
    wire [4:0]  writereg;
    wire [31:0] pcnext, pcnextbr, pcplus4, pcbranch;
    wire [31:0] signimm, signimmsh;
    wire [31:0] srca, srcb;
    wire [31:0] result;
    wire        pcsrc;

    // Next PC logic
    assign pcplus4 = pc + 4;
    assign signimmsh = {signimm[29:0], 2'b00};
    assign pcbranch = pcplus4 + signimmsh;
    assign pcsrc = branch & zero;
    assign pcnextbr = pcsrc ? pcbranch : pcplus4;
    assign pcnext = jump ? {pcplus4[31:28], instr[25:0], 2'b00} : pcnextbr;

    always @(posedge clk or posedge reset) begin
        if (reset) pc <= 0;
        else       pc <= pcnext;
    end

    // Register File Logic
    assign writereg = regdst ? instr[15:11] : instr[20:16];
    assign result = memtoreg ? readdata : aluout;

    regfile rf(clk, regwrite, instr[25:21], instr[20:16], writereg, result, srca, writedata);

    // ALU Logic
    assign signimm = {{16{instr[15]}}, instr[15:0]};
    assign srcb = alusrc ? signimm : writedata;

    alu alu_unit(srca, srcb, alucontrol, aluout, zero);
endmodule
