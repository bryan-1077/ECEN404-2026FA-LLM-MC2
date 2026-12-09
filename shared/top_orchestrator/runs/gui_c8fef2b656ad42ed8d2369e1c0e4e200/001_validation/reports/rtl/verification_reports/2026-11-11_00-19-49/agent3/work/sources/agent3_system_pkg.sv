`timescale 1ns/1ps
`include "uvm_macros.svh"
package agent3_system_pkg;
  import uvm_pkg::*;
  import dut_pkg::*;
  class agent3_system_sequence extends dut_sequence;
    `uvm_object_utils(agent3_system_sequence)
    function new(string name="agent3_system_sequence"); super.new(name); endfunction
    task body();
      dut_item req;
      int fd, parsed, operation, cycles, write_value, index=0, elapsed;
      bit [1-1:0] bank_value;
      bit [4-1:0] address_value;
      bit [32-1:0] data_value;
      string filename, vector_id;
      if (!$value$plusargs("AGENT3_VECTOR_FILE=%s",filename))
        `uvm_fatal("AGENT3_PLAN","Missing reproducible vector file")
      fd=$fopen(filename,"r");
      if (fd==0) `uvm_fatal("AGENT3_PLAN","Cannot open vector file")
      $display("AGENT3_RUNTIME_START|file=%s",filename);
      while (!$feof(fd)) begin
        parsed=$fscanf(fd,"%d %d %d %h %h %h %s\n",operation,cycles,write_value,bank_value,address_value,data_value,vector_id);
        if (parsed==7) begin
          if (index==0) $display("AGENT3_BEGIN|vector=%s",vector_id);
          if (operation==4 || operation==5) begin
            elapsed=0;
            while (!((operation==4 && vif.mon.completion===1 && vif.mon.service_write===0) ||
                     (operation==5 && vif.mon.dispatch===1)) && elapsed<cycles) begin
              @(vif.mon); elapsed++;
            end
            if (elapsed>=cycles) $display("AGENT3_GATE_MISSED|vector=%s|gate=%s",vector_id,operation==4 ? "pending_read_response" : "active_service");
            else $display("AGENT3_GATE_HIT|vector=%s|gate=%s|cycle=%0d",vector_id,operation==4 ? "pending_read_response" : "active_service",vif.cycle);
          end else begin
            req=dut_item::type_id::create("agent3_host_item");
            start_item(req);
          req.kind = operation;
          req.cycles = cycles;
          req.bank = bank_value;
          req.address = address_value;
          req.data = data_value;
          req.is_write = write_value;
          req.scenario = vector_id;
            if (operation==0)
              $display("AGENT3_ISSUE|vector=%s|step=%0d|cycle=%0d|bank=%0d|address=%h|write=%0d|data=%h",vector_id,index,vif.cycle,bank_value,address_value,write_value,data_value);
            finish_item(req);
          end
          index++;
        end else if (!$feof(fd)) `uvm_fatal("AGENT3_PLAN","Malformed vector record")
      end
      $fclose(fd);
      $display("AGENT3_END|vector=%s|steps=%0d",vector_id,index);
    endtask
  endclass
  class agent3_system_test extends dut_test;
    `uvm_component_utils(agent3_system_test)
    function new(string name,uvm_component parent); super.new(name,parent); endfunction
    function void build_phase(uvm_phase phase);
      dut_sequence::type_id::set_type_override(agent3_system_sequence::get_type());
      super.build_phase(phase);
    endfunction
  endclass
endpackage
