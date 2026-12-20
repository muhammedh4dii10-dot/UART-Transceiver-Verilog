`timescale 1ns/1ps
module uart_rx_tb;

reg clk;
reg rst_n;
reg rx;

wire [7:0] rx_data;
wire rx_valid;

// Baud rate configuration
parameter CLKS_PER_BIT = 16;

// Instantiate UART Receiver
uart_rx #(
    .CLKS_PER_BIT(CLKS_PER_BIT)
) DUT (
    .clk(clk),
    .rst_n(rst_n),
    .rx(rx),
    .rx_data(rx_data),
    .rx_valid(rx_valid)
);

// Clock generation: 10 ns period
always #5 clk = ~clk;


// Task to transmit one UART frame
task send_uart_byte;
    input [7:0] data;
    integer i;

    begin
        // Start bit
        rx = 1'b0;
        repeat(CLKS_PER_BIT)
            @(negedge clk);

        // Send 8 data bits (LSB first)
        for (i = 0; i < 8; i = i + 1) begin
            rx = data[i];

            repeat(CLKS_PER_BIT)
                @(negedge clk);
        end

        // Stop bit
        rx = 1'b1;

        // Wait for receiver to capture data
        wait(rx_valid == 1'b1);

        #1;

        // Check received data
        if (rx_data == data)
            $display("PASS: Sent = %h, Received = %h",
                     data, rx_data);
        else
            $display("FAIL: Sent = %h, Received = %h",
                     data, rx_data);

        repeat(CLKS_PER_BIT)
            @(negedge clk);
    end
endtask


// Main test sequence
initial begin

    clk = 0;
    rst_n = 0;
    rx = 1'b1;

    // Reset
    #20;
    rst_n = 1;

    #50;

    // Test different data patterns
    send_uart_byte(8'hA5);

    send_uart_byte(8'h55);

    send_uart_byte(8'hFF);

    send_uart_byte(8'h00);

    #100;

    $display("UART RX TEST COMPLETED");

    $finish;

end

endmodule

