// SPDX-FileCopyrightText: © 2024 Leo Moser <leo.moser@pm.me>
// SPDX-License-Identifier: Apache-2.0

`default_nettype none

module vga_test_top (
    input  logic        clk_i,
    input  logic        rst_i,
    
    // VGA signals
    output logic [5:0] rrggbb_o,
    output logic       hsync_o,
    output logic       vsync_o,
    output logic       next_vertical_o,
    output logic       next_frame_o
);
    /*
        SVGA Signal 800 x 600 @ 60 Hz
        with horizontal timing divided by 4
        clock = 10.0 MHz
    */

    // display sync signals and coordinates
    localparam CORDW = 12;  // screen coordinate width in bits
    logic [CORDW-1:0] sx, sy;
    logic hsync, vsync, de;
    logic de;
    logic next_frame;
    display_timings display_timings_i (
        .clk_pix (clk_i),
        .rst_pix (rst_i),  // wait for clock lock
        .sx,
        .sy,
        .hsync,
        .vsync,
        .de,
        .next_frame
    );

    logic [11:0] cur_time;
    
    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            cur_time <= '0;
        end else begin
            if (next_frame) begin
                cur_time <= cur_time + 1;
            end
        end
    end
    
    logic [7:0] sine_id;
    always_ff @(posedge clk_i) begin
        sine_id <= sx[7:0] + sy[9:2] + cur_time[9:2];
    end
    
    // Sine ROM
    logic [7:0] sine_data;
    sine_table #(
        .ROM_DEPTH  (64),  // number of entries in sine ROM for 0° to 90°
        .ROM_WIDTH  (8),   // width of sine ROM data in bits
        .ROM_FILE   ("sine_table_64x8.mem")   // sine table file to populate ROM
        ) sine_table_i (
        .id   (sine_id),  // table ID to lookup
        .data (sine_data[7:2])  // answer (fixed-point)
    );
    assign sine_data[1:0] = '0;
    
    logic [7:0] sine_data_d;
    logic [5:0] rgb_0, rgb_1, rgb_2, rgb_3;
    always_ff @(posedge clk_i) begin
          sine_data_d <= sine_data;
          rgb_0 <= sine_data_d[7:2];
          rgb_1 <= sy[9:2] ^ sx[7:0] + sine_data_d;
          rgb_2 <= sy[9:2] + sx[7:0] + sine_data_d;
          rgb_3 <= sy[9:2] * sx[7:0] + sine_data_d;
    end
    
    // Compose the final color
    logic [5:0] rgb_o;
    always_ff @(posedge clk_i) begin
        case (cur_time[10:9])
          2'b00: rgb_o <= rgb_0;
          2'b01: rgb_o <= rgb_1;
          2'b10: rgb_o <= rgb_2;
          2'b11: rgb_o <= rgb_3;
        endcase
    end

    logic de_d;
    logic [3:0] de_shift;
    always_ff @(posedge clk_i) begin
        de_shift <= {de_shift[2:0], de};
    end
    assign de_d = de_shift[3];  

    // Delay output signals one cycle
    // to account for rgb_d
    always_ff @(posedge clk_i) begin
        hsync_o         <= hsync;
        vsync_o         <= vsync;
        // rrggbb_o <= (de) ? (sx[0] ^ sy[2] ? 6'b110011 : 6'b001100) : '0;
        
        rrggbb_o <= (de_d) ? rgb_o : '0;
    end

endmodule
