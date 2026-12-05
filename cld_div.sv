module clk_div #(
    parameter CLK_FREQ = 100_000_000,
    parameter OUT_FREQ = 100_000
)(
    input  logic clk,
    input  logic rst,
    output logic clk_out,
    output logic sample_tick
);

    localparam DIV = CLK_FREQ / (2 * OUT_FREQ);
    localparam BC = (DIV > 1) ? $clog2(DIV) : 1;

    logic [BC-1:0] counter;


    assign sample_tick = clk_out && (counter == DIV - 1);
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= '0;
            clk_out <= 1'b0;
        end
        else if (counter == DIV - 1) begin
            counter <= '0;
            clk_out <= ~clk_out;
        end
        else
            counter <= counter + 1'b1;
    end

endmodule