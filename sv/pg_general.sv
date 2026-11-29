/*
  File Name: pg_general.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

/* verilator lint_off UNOPTFLAT */
module pg_general (
  input logic i_p_ik,
  input logic i_g_ik,
  input logic i_p_km1_j,
  input logic i_g_km1_j,
  output logic o_p_ij,
  output logic o_g_ij
);
  
  assign o_p_ij = i_p_ik & i_p_km1_j;
  assign o_g_ij = i_g_ik | (i_p_ik & i_g_km1_j);
endmodule
/* verilator lint_on UNOPTFLAT */