/*
  File Name: upcnt.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module upcnt #(
  parameter int WIDTH = 8
)(
  input logic clk,
  input logic rst_n,
  input logic i_en,
  output logic [WIDTH-1:0] o_data
);

  logic [WIDTH-1:0] cnt;

  always_ff @(posedge clk) begin
    if (!rst_n)
      cnt <= '0;
    else if (i_en)
      cnt <= cnt + 1;
  end

  assign o_data = cnt;

endmodule
