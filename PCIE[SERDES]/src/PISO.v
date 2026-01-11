//==========================================PCIe -- PISO DESIGN CODE===================================================

module piso #(parameter WIDTH=10)(input clk, rst,[WIDTH-1:0]in,input mode,output reg out);
reg [WIDTH-1:0]temp;

always@(posedge clk or negedge rst)
begin
        if(!rst)
               begin
                    temp<=0;  
                    out<=0;
               end
           
            else
                begin
                if(mode)
                    temp<=in;
                    else
                        begin
                              out<=temp[0];
                              temp<={1'b0,temp[WIDTH-1:1]};
                               
                        end
                 end       
end
endmodule

