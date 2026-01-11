//==================================================TEST BENCH CODE==============================================
module tb #(parameter width=8,depth=8)();
    reg wr_clk,rd_clk,rst,wr,rd;
    reg [width-1:0] d_in;
    wire [width-1:0] d_out;
    wire full,empty;
    
    integer i,finish;
    
    //INSTANTIATION
    afifo #(.width(8),.depth(8)) ASYNCFIFO (.*);

    //CLK GENERATION FOR WR AND RD
    initial wr_clk=0;
    always #5 wr_clk=~wr_clk;

    initial rd_clk=0;
    always #7 rd_clk=~rd_clk;

    initial begin
        rst=0;
    #20 rst=1;
    end

    task write;
        begin
            wr=1; rd=0;
            for(i=0; i<depth; i=i+1)
                begin
                    d_in = {$random} %101;
                    #10;
                end
        end
    endtask

    task read;
        begin
            rd=1;wr=0;
        end
    endtask

    initial begin
        wait(rst)
        write();
        #50;
        read();
    end

    //MONITOR DISPLAY
    initial begin
        $display("wr_clk\trd_clk\trst\twr\trd\tDATA_IN\tDATA_OUT\tEMPTY\tFULL\tTIME\t");
        $monitor("%b\t%b\t%b\t%b\t%b\t%d\t%d\t%b\t%b\t%0t",wr_clk,rd_clk,rst,wr,rd,d_in,d_out,empty,full,$time);
    end

    initial #210 $stop;
endmodule
