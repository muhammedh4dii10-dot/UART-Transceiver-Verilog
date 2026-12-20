
module uart_rx #(
    parameter CLKS_PER_BIT = 5208
)(
    input clk,
    input rst_n,
    input rx,
    output reg [7:0] rx_data,
    output reg rx_valid
    );
localparam IDLE       = 3'b000;
localparam START_BIT  = 3'b001;
localparam DATA_BITS  = 3'b010;
localparam STOP_BIT   = 3'b011;

reg [2:0] state;
reg [31:0] clk_count;
reg [2:0] bit_index;
reg [7:0] rx_shift;

// Synchronize asynchronous RX input
reg rx_sync1, rx_sync2;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        rx_sync1 <= 1'b1;
        rx_sync2 <= 1'b1;
    end
    else begin
        rx_sync1 <= rx;
        rx_sync2 <= rx_sync1;
    end
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
        clk_count <= 0;
        bit_index <= 0;
        rx_shift <= 0;
        rx_data <= 0;
        rx_valid <= 0;
    end
    else begin
        rx_valid <= 1'b0;

        case (state)

            IDLE: begin
                clk_count <= 0;
                bit_index <= 0;

                if (rx_sync2 == 1'b0)
                    state <= START_BIT;
            end

            START_BIT: begin
                if (clk_count < (CLKS_PER_BIT/2)-1)
                    clk_count <= clk_count + 1;
                else begin
                    clk_count <= 0;

                    if (rx_sync2 == 1'b0)
                        state <= DATA_BITS;
                    else
                        state <= IDLE;
                end
            end

            DATA_BITS: begin
                if (clk_count < CLKS_PER_BIT-1)
                    clk_count <= clk_count + 1;
                else begin
                    clk_count <= 0;
                    rx_shift[bit_index] <= rx_sync2;

                    if (bit_index < 7)
                        bit_index <= bit_index + 1;
                    else
                        state <= STOP_BIT;
                end
            end

            STOP_BIT: begin
                if (clk_count < CLKS_PER_BIT-1)
                    clk_count <= clk_count + 1;
                else begin
                    clk_count <= 0;

                    if (rx_sync2 == 1'b1) begin
                        rx_data <= rx_shift;
                        rx_valid <= 1'b1;
                    end

                    state <= IDLE;
                end
            end

            default: state <= IDLE;

        endcase
    end
end

endmodule
