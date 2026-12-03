`timescale 1ps/1ps

module clk_gen (
    input  wire clk_in50,
    input  wire reset,
    output wire clk_25m,
    output wire clk_125m,
    output wire cam_xclk,
    output wire locked
);

    wire clkin1_buf;
    IBUF clkin1_ibufg (
        .I (clk_in50),
        .O (clkin1_buf)
    );

    wire clkfbout;
    wire clkfbout_buf;
    wire clk0_unbuf, clk1_unbuf, clk2_unbuf;

    MMCME2_ADV #(
        .BANDWIDTH            ("OPTIMIZED"),
        .CLKOUT4_CASCADE      ("FALSE"),
        .COMPENSATION         ("ZHOLD"),
        .STARTUP_WAIT         ("FALSE"),
        .DIVCLK_DIVIDE        (1),
        .CLKFBOUT_MULT_F      (12.500), // 50 * 12.5 = 625 MHz VCO
        .CLKFBOUT_PHASE       (0.000),
        .CLKFBOUT_USE_FINE_PS ("FALSE"),
        .CLKOUT0_DIVIDE_F     (25.000), // 625 / 25 = 25 MHz (Pixel Clock)
        .CLKOUT0_PHASE        (0.000),
        .CLKOUT0_DUTY_CYCLE   (0.500),
        .CLKOUT0_USE_FINE_PS  ("FALSE"),
        .CLKOUT1_DIVIDE       (5),      // 625 / 5 = 125 MHz (TMDS Bit Clock)
        .CLKOUT1_PHASE        (0.000),
        .CLKOUT1_DUTY_CYCLE   (0.500),
        .CLKOUT1_USE_FINE_PS  ("FALSE"),
        .CLKOUT2_DIVIDE       (26),     // 625 / 26 = 24.038 MHz (Camera XCLK)
        .CLKOUT2_PHASE        (0.000),
        .CLKOUT2_DUTY_CYCLE   (0.500),
        .CLKOUT2_USE_FINE_PS  ("FALSE"),
        .CLKIN1_PERIOD        (20.000)
    ) mmcm_adv_inst (
        .CLKFBOUT             (clkfbout),
        .CLKFBOUTB            (),
        .CLKOUT0              (clk0_unbuf),
        .CLKOUT0B             (),
        .CLKOUT1              (clk1_unbuf),
        .CLKOUT1B             (),
        .CLKOUT2              (clk2_unbuf),
        .CLKOUT2B             (),
        .CLKOUT3              (),
        .CLKOUT3B             (),
        .CLKOUT4              (),
        .CLKOUT5              (),
        .CLKOUT6              (),
        .CLKFBIN              (clkfbout_buf),
        .CLKIN1               (clkin1_buf),
        .CLKIN2               (1'b0),
        .CLKINSEL             (1'b1),
        .DADDR                (7'h0),
        .DCLK                 (1'b0),
        .DEN                  (1'b0),
        .DI                   (16'h0),
        .DO                   (),
        .DRDY                 (),
        .DWE                  (1'b0),
        .PSCLK                (1'b0),
        .PSEN                 (1'b0),
        .PSINCDEC             (1'b0),
        .PSDONE               (),
        .LOCKED               (locked),
        .CLKINSTOPPED         (),
        .CLKFBSTOPPED         (),
        .PWRDWN               (1'b0),
        .RST                  (reset)
    );

    BUFG clkfb_bufg (
        .I (clkfbout),
        .O (clkfbout_buf)
    );

    BUFG clkout0_bufg (
        .I (clk0_unbuf),
        .O (clk_25m)
    );

    BUFG clkout1_bufg (
        .I (clk1_unbuf),
        .O (clk_125m)
    );

    BUFG clkout2_bufg (
        .I (clk2_unbuf),
        .O (cam_xclk)
    );

endmodule
