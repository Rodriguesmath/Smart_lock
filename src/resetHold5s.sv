module resetHold5s #(
    parameter TIME_TO_RST = 5  // Tempo mínimo (s) segurando botão
) (
    input  logic clk,         // Clock de entrada (ex: 1kHz)
    input  logic reset_in,    // Botão de reset (ativo alto)
    output logic reset_out    // Reset real do sistema (ativo alto)
);

    localparam CLK_FREQ_HZ = 50000000;
    localparam COUNT_MAX = TIME_TO_RST * CLK_FREQ_HZ;

    logic [$clog2(COUNT_MAX)-1:0] counter_reg;

    always_ff @(posedge clk) begin
        if (reset_in) begin
            if (counter_reg < COUNT_MAX) begin
                counter_reg <= counter_reg + 1;
            end
        end else begin
            counter_reg <= 0;
        end
    end

    // Ativa reset_out somente se o botão foi segurado pelo tempo mínimo
    assign reset_out = (counter_reg >= COUNT_MAX);

endmodule
