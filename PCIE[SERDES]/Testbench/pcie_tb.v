//==========================================================TEST BENCH TOP CODE======================================================================

module tb();
reg clk,rst,s_en,d_en,m_piso,m_sipo;
reg [7:0]datain;
wire [7:0]dataout;

top rtl(.*);

        task run(input [7:0] DATA);
            begin
                    datain=DATA;
                    s_en=1; #10;
                    s_en=0;
                    #10;
                    m_piso=1; #10;
                    m_piso=0; 
                    m_sipo=1;
                    #110;
                    m_sipo=0;
                    #10;
                    d_en=1; #10;
                    d_en=0; #10;
            end
        endtask

initial clk=0;
always #5 clk=~clk;

initial
begin
rst=0;
#20; rst=1;
end

initial begin
    wait(rst==1);
    run($random);
    run($random);
    run($random);
    run(8'hfa);
    run(8'hce);
    run(8'hab);
    run(8'hcd);
    $stop;
end

//========MONITOR DISPLAY========
    initial begin
         $display("Time\tclk\trst\tScramEna\tDescramEna\tData_In\tData_Out\t");
        $monitor("%0t\t%b\t%b\t%b\t%b\t%b\t%b\t", $time, clk, rst, s_en, d_en, datain, dataout);
    end

endmodule

