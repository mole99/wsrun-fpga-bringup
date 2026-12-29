// SPDX-FileCopyrightText: © 2026 FABulous Contributors
// SPDX-License-Identifier: Apache-2.0

`default_nettype none

module vga_test (
    // Clock
    input clk,

    // Tiny VGA
    output wire [1:0] tinyvga_r,
    output wire [1:0] tinyvga_g,
    output wire [1:0] tinyvga_b,
    output wire       tinyvga_hs,
    output wire       tinyvga_vs,
    
    // Switches
    input wire sw0,
    input wire sw1,
    input wire sw2,
    input wire sw3,
  
    // RGB0
    output wire rgb0_r,
    output wire rgb0_g,
    output wire rgb0_b,

    // RGB1
    output wire rgb1_r,
    output wire rgb1_g,
    output wire rgb1_b
);
    wire sys_rst, rst;
    SYS_RESET sys_reset (
        .RESET (sys_rst)
    );

    GBUF gbuf0 (
        .IN   (sys_rst),
        .OUT  (rst)
    );

    // Make it so that we can use
    // rst in normal fabric routing
    wire rst_fabric;
    LUTFF_SS sync_rst (
        .CLK  (clk),
        .S    (rst),
        .D    (1'b0),
        .O    (rst_fabric)
    );

    wire [5:0] rrggbb;
    wire hsync;
    wire vsync;
    
    vga_test_top vga_test_top_inst (
        .clk_i     (clk),
        .rst_i     (rst_fabric),

        // VGA signals
        .rrggbb_o         (rrggbb),
        .hsync_o          (hsync),
        .vsync_o          (vsync),
        .next_vertical_o  (),
        .next_frame_o     ()
    );

    // Output PMOD - Tiny VGA
    
    assign tinyvga_r = rrggbb[5:4];
    assign tinyvga_g = rrggbb[3:2];
    assign tinyvga_b = rrggbb[1:0];
    assign tinyvga_vs = vsync;
    assign tinyvga_hs = hsync;
    
    assign rgb0_r = !(sw0 ^ sw3);
    assign rgb0_g = !(sw1 ^ sw3);
    assign rgb0_b = !(sw2 ^ sw3);

    assign rgb1_r = !(sw0 ^ sw3);
    assign rgb1_g = !(sw1 ^ sw3);
    assign rgb1_b = !(sw2 ^ sw3);
    
    /*assign tinyvga_r = {sw0, sw0};
    assign tinyvga_g = {sw1, sw1};
    assign tinyvga_b = {sw2, sw2};
    assign tinyvga_vs = sw3;
    assign tinyvga_hs = sw3;*/

endmodule
