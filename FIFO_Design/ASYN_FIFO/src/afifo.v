//=============================================ASYNCHRONOUS FIFO DESIGN CODE===========================================
module afifo #(parameter width=8, depth=8)(
    input wr_clk, rd_clk, rst, wr, rd,
    input [width-1:0] d_in,
    output reg [width-1:0] d_out,
    output full, empty
);
    integer i;
    reg [$clog2(depth):0] wr_ptr_bin, rd_ptr_bin;
    reg [$clog2(depth):0] wr_ptr_gray, rd_ptr_gray;
    reg [width-1:0] mem[depth-1:0];

    // ---- Synchronizer registers ----
    reg [$clog2(depth):0] rd_ptr_gray_sync1, rd_ptr_gray_sync2;
    reg [$clog2(depth):0] wr_ptr_gray_sync1, wr_ptr_gray_sync2;

    // ---- Next pointer computation ----
    wire [$clog2(depth):0] wr_ptr_bin_next, wr_ptr_gray_next;
    assign wr_ptr_bin_next  = wr_ptr_bin + (wr && !full);
    assign wr_ptr_gray_next = (wr_ptr_bin_next >> 1) ^ wr_ptr_bin_next;

    // ---- Full and Empty logic ----
    assign empty = (rd_ptr_gray == wr_ptr_gray_sync2);
    assign full  = (
      wr_ptr_gray_next == {~rd_ptr_gray_sync2[$clog2(depth):$clog2(depth)-1],
                           rd_ptr_gray_sync2[$clog2(depth)-2:0]}
    );


    //For Write Operation
       always @(posedge wr_clk or negedge rst)
       begin
    if(!rst)
        begin
            wr_ptr_bin <= 0;
            wr_ptr_gray <= 0;
            for(i=0;i<depth;i=i+1)
                mem[i] <= 0;
        end
    else if(wr && !full)
        begin
            mem[wr_ptr_bin] <= d_in;
            wr_ptr_bin <= wr_ptr_bin_next;   // use next pointer
            wr_ptr_gray <= wr_ptr_gray_next; // update gray ptr safely
        end
    end
        //For READ Operation 
        always @(posedge rd_clk or negedge rst)
        begin
            if(!rst)
                begin
                    //{d_out,rd_ptr_bin,rd_ptr_gray} <= 3'b000;
                    d_out <= 0;
                    rd_ptr_bin <= 0;
                    rd_ptr_gray <= 0;
                    
                end
            else if(rd && !empty)
                begin
                    d_out <= mem[rd_ptr_bin];
                    rd_ptr_bin <= rd_ptr_bin + 1;
                    rd_ptr_gray <= (rd_ptr_bin >> 1) ^ rd_ptr_bin;
                   // count <= count - 1;
                end
        end

        // In write clock domain: sync read pointer
        //reg [$clog2(depth):0] rd_ptr_gray_sync1,rd_ptr_gray_sync2;

        always @(posedge wr_clk or negedge rst)
        begin
            if(!rst)
                {rd_ptr_gray_sync1,rd_ptr_gray_sync2} <= 2'b00;
            else begin
                    rd_ptr_gray_sync1 <= rd_ptr_gray; //1st FF
                    rd_ptr_gray_sync2 <= rd_ptr_gray_sync1; //2nd FF
                 end
        end

        // In read clock domain:
       // reg [$clog2(depth):0]wr_ptr_gray_sync1,wr_ptr_gray_sync2;

        always @(posedge rd_clk or negedge rst)
        begin
            if(!rst)
                {wr_ptr_gray_sync1,wr_ptr_gray_sync2} <= 2'b00;
            else begin
                    wr_ptr_gray_sync1 <= wr_ptr_gray;//1st FF
                    wr_ptr_gray_sync2 <= wr_ptr_gray_sync1; //2nd FF
                 end
        end
endmodule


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
