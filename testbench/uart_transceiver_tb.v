`timescale 1ns / 1ps

module uart_transceiver_tb;

reg clk;
reg rst_n;
reg tx_start;
reg [7:0] tx_data;

wire tx;
wire [7:0] rx_data;
wire rx_valid;
wire tx_busy;

// Instantiate UART Transceiver
uart_transceiver #(
    .CLKS_PER_BIT(16)
) DUT (
    .clk(clk),
    .rst_n(rst_n),
    .tx_start(tx_start),
    .tx_data(tx_data),
    .tx(tx),
    .rx_data(rx_data),
    .rx_valid(rx_valid),
    .tx_busy(tx_busy)
);

// 10 ns clock period
always #5 clk = ~clk;


// Task to transmit and verify one byte
task test_uart;
    input [7:0] data;

    begin
        @(negedge clk);

        tx_data = data;
        tx_start = 1'b1;

        @(negedge clk);
        tx_start = 1'b0;

        // Wait for receiver to capture data
        wait(rx_valid == 1'b1);

        #1;

        if (rx_data === data)
            $display("PASS: Sent = %h, Received = %h",
                     data, rx_data);
        else
            $display("FAIL: Sent = %h, Received = %h",
                     data, rx_data);

        wait(tx_busy == 1'b0);

        repeat(4) @(negedge clk);
    end
endtask


initial begin

    clk = 0;
    rst_n = 0;
    tx_start = 0;
    tx_data = 8'h00;

    // Apply reset
    #20;
    rst_n = 1;

    #50;

    // UART loopback tests
    test_uart(8'hA5);
    test_uart(8'h55);
    test_uart(8'hFF);
    test_uart(8'h00);

    #100;

    $display("--------------------------------");
    $display("UART TRANSCEIVER TEST COMPLETED");
    $display("--------------------------------");

    $finish;

end

endmodule