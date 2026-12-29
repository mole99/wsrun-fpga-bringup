// SPDX-FileCopyrightText: © 2026 Leo Moser <leo.moser@pm.me>
// SPDX-License-Identifier: Apache-2.0

`default_nettype none

module ringo_pwm (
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

    // 201 inverter = 1.258291 MHz (roughly, using this chip, at room temperature...)
    // 101 inverter = 2.468399 MHz    
    
    parameter STAGES = 101;
    
    logic [STAGES-1:0] inverter_output;

    // Make a loop of inverters
    generate
    for (genvar i=0; i<STAGES; i++) begin
        if (i==0) begin
            (* keep *) LUT1 #(
              .INIT (2'b01)
            ) inv (
                .I0 (inverter_output[STAGES-1]),
                .O  (inverter_output[i])
            );
        end else begin
            (* keep *) LUT1 #(
              .INIT (2'b01)
            ) inv (
                .I0 (inverter_output[i-1]),
                .O  (inverter_output[i])
            );
        end
    end
    endgenerate

    // Make it a clock
    logic clk;
    GBUF gbuf (
        .IN   (inverter_output[0]),
        .OUT  (clk)
    );
    
    // Counter, no reset
    logic [21:0] counter;
    always_ff @(posedge clk) begin
        counter <= counter + 1;
    end

    assign rgb0_r = inverter_output[0];
    assign rgb0_g = counter[0];
    assign rgb0_b = counter[7];

    assign rgb1_r = counter[19]; // 1.2 Hz
    assign rgb1_g = counter[20]; // 0.6 Hz
    assign rgb1_b = counter[21]; // 0.3 Hz

endmodule
