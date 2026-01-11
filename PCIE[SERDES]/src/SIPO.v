//=========================================================PCIe --SIPO DESIGN CODE===============================================================

module sipo#(parameter width=10)(input clk,rst,in,mode,output reg [width-1:0]out);
reg [width-1:0]temp;

always @ (posedge clk or negedge rst)
begin
     if(!rst)
         begin
               temp<=0;
               out<=0;
         end
         else if(mode)
             
                    temp<={in,temp[width-1:1]};
                  else
                      assign out=temp;
end
endmodule

