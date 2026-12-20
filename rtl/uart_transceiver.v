`timescale 1ns / 1ps
module uart_transceiver #(
    parameter CLKS_PER_BIT = 16
)(
    input clk,
    input rst_n,
    input tx_start,
    input [7:0] tx_data,
    output tx,
    output [7:0] rx_data,
    output rx_valid,
    output tx_busy
);

    // Internal loopback connection
    wire uart_line;

    // UART Transmitter
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) transmitter (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(uart_line),
        .tx_busy(tx_busy)
    );

    // UART Receiver
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) receiver (
        .clk(clk),
        .rst_n(rst_n),
        .rx(uart_line),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

    assign tx = uart_line;

endmodule
