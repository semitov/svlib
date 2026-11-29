/*
  File Name: booth_enc.sv
  Author: Pietro Levo
  Email: pietro.levo@outlook.com
*/

`timescale 1ns / 1ps

module booth_enc (
  input  logic [2:0] i_x,
  output logic [1:0] o_enc,
  output logic       o_zero
);

  // Radix-4 Booth encoding:
  // 000 ->  0
  // 001 -> +A
  // 010 -> +A
  // 011 -> +2A
  // 100 -> -2A
  // 101 -> -A
  // 110 -> -A
  // 111 ->  0
  always_comb begin
    o_zero = 1'b0;
    o_enc  = 2'b00;

    case (i_x)
      3'b000, 3'b111: begin
        o_zero = 1'b1;
        o_enc  = 2'b00;
      end
      3'b001, 3'b010: begin
        o_zero = 1'b0;
        o_enc  = 2'b00; // +A
      end
      3'b011: begin
        o_zero = 1'b0;
        o_enc  = 2'b01; // +2A
      end
      3'b100: begin
        o_zero = 1'b0;
        o_enc  = 2'b11; // -2A
      end
      3'b101, 3'b110: begin
        o_zero = 1'b0;
        o_enc  = 2'b10; // -A
      end
      default: begin
        o_zero = 1'b1;
        o_enc  = 2'b00;
      end
    endcase
  end

endmodule