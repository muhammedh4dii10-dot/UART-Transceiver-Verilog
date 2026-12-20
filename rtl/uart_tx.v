
module uart_tx #(
    parameter CLKS_PER_BIT = 5208
)(
    input clk,
    input rst_n,
    input tx_start,
    input [7:0] tx_data,
    output reg tx,
    output reg tx_busy
    );
localparam IDLE  = 2'b00;
localparam START = 2'b01;
localparam DATA  = 2'b10;
localparam STOP  = 2'b11;

reg [1:0] state;
reg [31:0] clk_count;
reg [2:0] bit_index;
reg [7:0] tx_shift;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state <= IDLE;
        tx <= 1'b1;
        tx_busy <= 1'b0;
        clk_count <= 0;
        bit_index <= 0;
        tx_shift <= 0;
    end
    else begin
        case (state)

            IDLE: begin
                tx <= 1'b1;
                tx_busy <= 1'b0;
                clk_count <= 0;

                if (tx_start) begin
                    tx_shift <= tx_data;
                    tx_busy <= 1'b1;
                    state <= START;
                end
            end

            START: begin
                tx <= 1'b0;

                if (clk_count < CLKS_PER_BIT-1)
                    clk_count <= clk_count + 1;
                else begin
                    clk_count <= 0;
                    bit_index <= 0;
                    tx <= tx_shift[0];
                    tx_shift <= tx_shift >> 1;
                    state <= DATA;
                end
            end

            DATA: begin
                if (clk_count < CLKS_PER_BIT-1)
                    clk_count <= clk_count + 1;
                else begin
                    clk_count <= 0;

                    if (bit_index < 7) begin
                        bit_index <= bit_index + 1;
                        tx <= tx_shift[0];
                        tx_shift <= tx_shift >> 1;
                    end
                    else begin
                        state <= STOP;
                        tx <= 1'b1;
                    end
                end
            end

            STOP: begin
                if (clk_count < CLKS_PER_BIT-1)
                    clk_count <= clk_count + 1;
                else begin
                    clk_count <= 0;
                    tx <= 1'b1;
                    tx_busy <= 1'b0;
                    state <= IDLE;
                end
            end

        endcase
    end
end

endmodule