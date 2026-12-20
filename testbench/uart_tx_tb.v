
`timescale 1ns / 1ps

module uart_tx_tb;

reg clk;
reg rst_n;
reg tx_start;
reg [7:0] tx_data;

wire tx;
wire tx_busy;

// Instantiate UART transmitter
uart_tx #(
    .CLKS_PER_BIT(16)
) DUT (
    .clk(clk),
    .rst_n(rst_n),
    .tx_start(tx_start),
    .tx_data(tx_data),
    .tx(tx),
    .tx_busy(tx_busy)
);

// Generate clock
always #5 clk = ~clk;

// Test sequence
initial begin

    clk = 0;
    rst_n = 0;
    tx_start = 0;
    tx_data = 8'h00;

    // Apply reset
    #20;
    rst_n = 1;

    // Send data A5
    #20;
    tx_data = 8'hA5;
    tx_start = 1;

    #10;
    tx_start = 0;

    // Wait for transmission
    wait(tx_busy == 0);
    #20;

    $display("Transmission completed");
    $display("Data transmitted: %h", tx_data);

    #100;
    $finish;

end

endmodule
