`timescale 1ns/1ps

module testbench();
    reg         clk;
    reg         reset;
    wire [31:0] writedata, dataadr;
    wire        memwrite;

    // Instantiate device to be tested
    top dut(clk, reset, writedata, dataadr, memwrite);

    // Generate VCD file for GTKWave
    initial begin
        $dumpfile("mips_tb.vcd");
        $dumpvars(0, testbench);
    end

    // Initialize test
    initial begin
        reset <= 1; #22; reset <= 0;
    end

    // Generate clock
    always begin
        clk <= 1; #5; clk <= 0; #5;
    end

    // Check results
    always @(negedge clk) begin
        if(memwrite) begin
            if(dataadr === 84 & writedata === 7) begin
                $display("Simulation succeeded");
                $finish;
            end else if (dataadr !== 80) begin
                $display("Simulation failed");
                $finish;
            end
        end
    end
endmodule

