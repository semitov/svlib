/*
  File Name: g_general.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module g_general (
  input logic i_g_ik,
  input logic i_p_ik,
  input logic i_g_km1_j,
  output logic o_g_ij
);
  assign o_g_ij = i_g_ik | (i_p_ik & i_g_km1_j);
endmodule