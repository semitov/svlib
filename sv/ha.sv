/*
  File Name: ha.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module ha (
  input  logic i_a,
  input  logic i_b,
  output logic o_sum,
  output logic o_carry
);

  always_comb begin
    o_sum = i_a ^ i_b;
    o_carry = i_a & i_b;
  end

endmodule