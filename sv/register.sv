/*
  File Name: reg.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module register #(
  parameter int WIDTH = 8
)(
  input logic clk,
  input logic rst_n,
  input logic i_en,
  input logic [WIDTH-1:0] i_data,
  output logic [WIDTH-1:0] o_data
);

  always_ff @(posedge clk) begin
    if (!rst_n)
      o_data <= '0;
    else if (i_en)
      o_data <= i_data;
  end

endmodule
