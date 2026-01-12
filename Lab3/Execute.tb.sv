`include "data_defs.v"
// `include "Packet.sv"
// `include "Generator.sv"
// `include "Scoreboard.sv"
// `include "Driver.sv"
// `include "Receiver.sv"

import Packet_sv_unit::Packet;
import Generator_sv_unit::Generator;
import Driver_sv_unit::Driver;
import Receiver_sv_unit::Receiver;
import Scoreboard_sv_unit::Scoreboard;

program Execute_test(Execute_io.TB Execute, DUT_probe_if Prober);
	parameter   reg_wd    	=   `REGISTER_WIDTH;
	Generator  	generator;	// generator object
	Driver     	drvr;		// driver objects
	Scoreboard 	sb;			// scoreboard object
	Receiver 	rcvr;		// Receiver Object
	
	Packet 	pkt_sent;
	int 	count = 0;
	int 	number_packets;
	
	initial begin
		number_packets = 100;
		pkt_sent = new;
        generator = new("Generator", number_packets);
		sb = new; // NOTE THAT THERE ARE DEFAULT VALUES FOR THE NEW FUNCTION 
					// FOR THE SCOREBOARD 
		drvr = new("drvr[0]", generator.in_box, sb.driver_mbox, Execute);
		rcvr = new("rcvr[0]", sb.receiver_mbox, Execute, Prober);  
		reset();
		generator.start();
		drvr.start(); 
		sb.start();
		rcvr.start();
    		repeat(number_packets+1) @(Execute.cb);
			$display($time, "WE ARE DONE .. GO HOME AND SLEEP!!! .. ACTUALLY NOT YET .. ");
	  	end

	task reset();
		$display ($time, "ns:  [RESET]  Design Reset Start");
		Execute.reset 			<= 1'b1; 
	  	Execute.cb.enable_ex 		<= 1'b0; 
		repeat(5) @(Execute.cb);
		Execute.cb.enable_ex   	 	<= 1'b1;
		Execute.reset 			<= 1'b0;
		$display ($time, "ns:  [RESET]  Design Reset End");
	endtask

// This is the end of the TB
endprogram
