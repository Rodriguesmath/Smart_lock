module FechaduraTop (
    input  logic clk, rst, sensor_de_contato, botao_interno,
    input  logic [3:0] matricial_col,
    output logic [3:0] matricial_lin,
    output logic [6:0] dispHex0, dispHex1, dispHex2, dispHex3, dispHex4, dispHex5,
    output logic tranca, bip
);

    // ----------------------------------------------------------------
    // Sinais internos
    // ----------------------------------------------------------------
    logic [3:0] key_value;
    logic key_valid, bcd_enable, setup_on, setup_end;
    setupPac_t setupPacketNew, setupPacketOld;
    bcdPac_t bcdPacket;

    logic [5:0][3:0] bcd_out_setup, bcd_out_operacional;
    logic bcd_enable_setup, bcd_enable_operacional;

    wire clk_10;       // Clock de 1 kHz
    logic reset_5;  // Reset filtrado (5s segurando)

    // ----------------------------------------------------------------
    // Instância do filtro de reset
    // ----------------------------------------------------------------
    resetHold5s #(
        .TIME_TO_RST(5) // Segurar botão 5 segundos
    ) u_resetHold5s (
        .clk(clk),     // Contagem feita no clock de 1 kHz
        .reset_in(rst),   // Botão de reset externo
        .reset_out(reset_5) // Reset filtrado
    );

    // ----------------------------------------------------------------
    // Decoder do teclado matricial
    // ----------------------------------------------------------------
    matrixKeyDecoder u_matrixKeyDecoder (
        .clk(clk_10),
        .reset(reset_5),
        .col_matrix(matricial_col),
        .lin_matrix(matricial_lin),
        .tecla_value(key_value),
        .tecla_valid(key_valid)
    );

    // ----------------------------------------------------------------
    // Módulo de configuração
    // ----------------------------------------------------------------
    setup u_setup(
        .clk(clk_10), 
        .rst(reset_5),
        .key_valid(key_valid),
        .key_code(key_value),
        .bcd_out(bcd_out_setup),
        .bcd_enable(bcd_enable_setup),
        .data_setup_new(setupPacketNew),
        .data_setup_old(setupPacketOld),
        .setup_on(setup_on),
        .setup_end(setup_end)
    );

    // ----------------------------------------------------------------
    // Módulo operacional
    // ----------------------------------------------------------------
    operacional u_operacional(
        .clk(clk_10), 
        .rst(reset_5), 
        .sensor_de_contato(sensor_de_contato), 
        .botao_interno(botao_interno),
        .key_valid(key_valid),
        .key_code(key_value),
        .bcd_out(bcd_out_operacional),
        .bcd_enable(bcd_enable_operacional),
        .tranca(tranca), 
        .bip(bip),
        .setup_on(setup_on),
        .setup_end(setup_end),
        .data_setup_old(setupPacketOld),
        .data_setup_new(setupPacketNew)
    );

    // ----------------------------------------------------------------
    // Controlador dos 6 displays
    // ----------------------------------------------------------------
    SixDigit7SegCtrl u_SixDigit7SegCrtl(
        .clk(clk_10), 
        .rst(reset_5),
        .enable(bcd_enable),
        .bcd_packet(bcdPacket),
        .HEX0(dispHex0), 
        .HEX1(dispHex1),
        .HEX2(dispHex2), 
        .HEX3(dispHex3), 
        .HEX4(dispHex4), 
        .HEX5(dispHex5)
    );

    // ----------------------------------------------------------------
    // Divisor de frequência para gerar 1 kHz
    // ----------------------------------------------------------------
    divfreq my_divfreq(
        .reset(reset_5), 
        .clock(clk), 
        .clk_i(clk_10)
    );

    // ----------------------------------------------------------------
    // Multiplexação entre dados de setup e dados operacionais
    // ----------------------------------------------------------------
    always_comb begin
        if (setup_on) begin
            bcdPacket  = bcd_out_setup;
            bcd_enable = bcd_enable_setup;
        end else begin
            bcdPacket  = bcd_out_operacional;
            bcd_enable = bcd_enable_operacional;
        end
    end

endmodule

