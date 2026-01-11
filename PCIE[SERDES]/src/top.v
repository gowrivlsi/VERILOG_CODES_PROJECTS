//===========================================================PCIe SEREDS TOP MODULE DESIGN CODE===================================================

`include "scrambler.v"
`include "encoder.v"
`include "PISO.v"
`include "SIPO.v"
`include "decoder.v"
`include "descrambler.v"
module top(input clk,rst,s_en,d_en,m_piso,m_sipo,
           input [7:0]datain,
           output [7:0]dataout  
          );

wire[7:0]s_out,des_in;
wire[9:0]e_out,dec_in;
wire p_out;


//scrambler

scrambler SCR(.clk(clk),
               .rst(rst),
               .enable(s_en),
               .datain(datain),
               .dataout(s_out)
               );
//encoder

encoder ENC(.data_in(s_out),
             .rd(1'b1),
             .k(1'b0),
             .data_out(e_out)
                );

//PISO

piso PISO(.clk(clk),
          .rst(rst),
          .in(e_out),
          .mode(m_piso),
          .out(p_out)
          );
//SIPO

sipo SIPO(.clk(clk),
          .rst(rst),
          .in(p_out),
          .mode(m_sipo),
          .out(dec_in)
          );

//decoder

decoder DEC(.data_in(dec_in),
             .rd(1'b1),
             .k(1'b0),
             .data_out(des_in)
                );

// descrambler

descrambler DES(.clk(clk),
               .rst(rst),
               .enable(d_en),
               .data_in(des_in),
               .data_out(dataout)
               );

endmodule
