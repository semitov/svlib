/*
  File Name: booth.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module booth #(
  parameter int NBIT = 16
) (
  input  logic [NBIT-1:0]     i_a,
  input  logic [NBIT-1:0]     i_b,
  output logic [(2*NBIT)-1:0] o_pp0,
  output logic [(2*NBIT)-1:0] o_pp1,
  output logic [(2*NBIT)-1:0] o_pp2,
  output logic [(2*NBIT)-1:0] o_pp3,
  output logic [(2*NBIT)-1:0] o_pp4,
  output logic [(2*NBIT)-1:0] o_pp5,
  output logic [(2*NBIT)-1:0] o_pp6,
  output logic [(2*NBIT)-1:0] o_pp7
);

  localparam int NUM_PP = NBIT / 2;

  logic [1:0]          enc_out_arr  [0:NUM_PP-1];
  logic                zero_out_arr [0:NUM_PP-1];
  logic [NBIT:0]       b_ext;

  logic [(2*NBIT)-1:0] a_mux_in;
  logic [(2*NBIT)-1:0] a2_mux_in;
  logic [(2*NBIT)-1:0] an_mux_in;
  logic [(2*NBIT)-1:0] a2n_mux_in;

  logic [(2*NBIT)-1:0] direct_mux_out [0:NUM_PP-1];
  logic [(2*NBIT)-1:0] shift_mux_out  [0:NUM_PP-1];

  always_comb begin
    a_mux_in   = (2*NBIT)'($signed(i_a));
    a2_mux_in  = $signed(a_mux_in) <<< 1;
    an_mux_in  = -$signed(a_mux_in);
    a2n_mux_in = -$signed(a2_mux_in);
  end

  assign b_ext = {i_b, 1'b0};

  genvar i;
  generate
    for (i = 0; i < NUM_PP; i++) begin : gen_booth_stage
      booth_enc u_enc (
        .i_x    (b_ext[(2*i)+2 : 2*i]),
        .o_enc  (enc_out_arr[i]),
        .o_zero (zero_out_arr[i])
      );

      booth_mux #(.WIDTH(2 * NBIT)) u_mux (
        .i_x0   (a_mux_in),
        .i_x1   (a2_mux_in),
        .i_x2   (an_mux_in),
        .i_x3   (a2n_mux_in),
        .i_zero (zero_out_arr[i]),
        .i_sel  (enc_out_arr[i]),
        .o_y    (direct_mux_out[i])
      );

      assign shift_mux_out[i] = $signed(direct_mux_out[i]) <<< (2 * i);
    end
  endgenerate

  assign o_pp0 = shift_mux_out[0];
  assign o_pp1 = shift_mux_out[1];
  assign o_pp2 = shift_mux_out[2];
  assign o_pp3 = shift_mux_out[3];
  assign o_pp4 = shift_mux_out[4];
  assign o_pp5 = shift_mux_out[5];
  assign o_pp6 = shift_mux_out[6];
  assign o_pp7 = shift_mux_out[7];

endmodule