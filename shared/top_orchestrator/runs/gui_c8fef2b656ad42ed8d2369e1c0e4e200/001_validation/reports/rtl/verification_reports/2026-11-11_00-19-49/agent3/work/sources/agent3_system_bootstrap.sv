`timescale 1ns/1ps
module agent3_system_bootstrap;
  import uvm_pkg::*;
  import agent3_system_pkg::*;
  // Static initialization registers the selected test before run_test.
  uvm_object_wrapper registration=agent3_system_test::get_type();
  bit previous_reset=0;
  bit [7-1:0] previous_start='0, previous_end='0;
  initial begin #1ps; $dumpvars(0, dut_tb_top.dut.u_bank1.u_tRAS_fsm.start, dut_tb_top.dut.u_bank1.u_tRAS_fsm.tRAS_done, dut_tb_top.dut.u_bank0.u_tRAS_fsm.start, dut_tb_top.dut.u_bank0.u_tRAS_fsm.tRAS_done, dut_tb_top.dut.u_bank1.u_activate_fsm.start, dut_tb_top.dut.u_bank1.u_activate_fsm.tRCD_done, dut_tb_top.dut.u_bank0.u_activate_fsm.start, dut_tb_top.dut.u_bank0.u_activate_fsm.tRCD_done, dut_tb_top.dut.u_refresh_controller.ref_req, dut_tb_top.dut.u_refresh_controller.ref_ack, dut_tb_top.dut.u_bank1.u_precharge_fsm.start, dut_tb_top.dut.u_bank1.u_precharge_fsm.tRP_done, dut_tb_top.dut.u_bank0.u_precharge_fsm.start, dut_tb_top.dut.u_bank0.u_precharge_fsm.tRP_done); end
  clocking timing @(posedge dut_tb_top.clk);
    default input #1step;
    input reset_n = dut_tb_top.bus.rst_n;
    input timer_0_start = dut_tb_top.dut.u_bank1.u_tRAS_fsm.start;
    input timer_0_end = dut_tb_top.dut.u_bank1.u_tRAS_fsm.tRAS_done;
    input timer_1_start = dut_tb_top.dut.u_bank0.u_tRAS_fsm.start;
    input timer_1_end = dut_tb_top.dut.u_bank0.u_tRAS_fsm.tRAS_done;
    input timer_2_start = dut_tb_top.dut.u_bank1.u_activate_fsm.start;
    input timer_2_end = dut_tb_top.dut.u_bank1.u_activate_fsm.tRCD_done;
    input timer_3_start = dut_tb_top.dut.u_bank0.u_activate_fsm.start;
    input timer_3_end = dut_tb_top.dut.u_bank0.u_activate_fsm.tRCD_done;
    input refresh_4_request = dut_tb_top.dut.u_refresh_controller.ref_req;
    input refresh_4_ack = dut_tb_top.dut.u_refresh_controller.ref_ack;
    input timer_5_start = dut_tb_top.dut.u_bank1.u_precharge_fsm.start;
    input timer_5_end = dut_tb_top.dut.u_bank1.u_precharge_fsm.tRP_done;
    input timer_6_start = dut_tb_top.dut.u_bank0.u_precharge_fsm.start;
    input timer_6_end = dut_tb_top.dut.u_bank0.u_precharge_fsm.tRP_done;
  endclocking
  initial forever begin
    @(dut_tb_top.bus.mon);
    #2ns; // Original monitor/scoreboard publishes its ledger at #1ns.
    if (dut_tb_top.bus.mon.rst_n!==1) begin
      if (!previous_reset) $display("AGENT3_TIMING_EVENT|event=reset|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
      previous_reset=1; previous_start='0; previous_end='0;
    end else begin
      previous_reset=0;
      if (dut_tb_top.bus.mon.act===1)
        $display("AGENT3_TIMING_EVENT|event=act|bank=%0d|cycle=%0d|vector=%s",dut_tb_top.bus.mon.selected_bank,dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
      if (dut_tb_top.bus.mon.refresh===1)
        $display("AGENT3_TIMING_EVENT|event=refresh_sample|value=1|dispatch=%0d|cycle=%0d|vector=%s",dut_tb_top.bus.mon.dispatch,dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
      if (dut_tb_top.bus.mon.txn_valid===1 || dut_tb_top.bus.mon.dispatch===1 || dut_tb_top.bus.mon.completion===1 || dut_tb_top.bus.mon.rsp_valid===1 || dut_tb_top.bus.mon.refresh===1)
        $display("AGENT3_SAMPLE|vector=%s|cycle=%0d|valid=%0d|ready=%0d|dispatch=%0d|completion=%0d|response=%0d|write=%0d|row_hit=%0d|row_miss=%0d|row_closed=%0d|full=%0d|refresh=%0d|outstanding=%0d|service_pending=%0d",dut_tb_top.bus.active_scenario,dut_tb_top.bus.cycle,dut_tb_top.bus.mon.txn_valid,dut_tb_top.bus.mon.txn_ready,dut_tb_top.bus.mon.dispatch,dut_tb_top.bus.mon.completion,dut_tb_top.bus.mon.rsp_valid,dut_tb_top.bus.mon.txn_is_write,dut_tb_top.bus.mon.row_hit,dut_tb_top.bus.mon.row_miss,dut_tb_top.bus.mon.row_closed,dut_tb_top.bus.mon.queue_full,dut_tb_top.bus.mon.refresh,dut_tb_top.bus.outstanding,dut_tb_top.bus.mon.service_pending);
    if (timing.timer_0_start===1 && previous_start[0]!==1)
      $display("AGENT3_TIMING_EVENT|event=start|rule=tRAS|channel=0|bank=1|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if (timing.timer_0_end===1 && previous_end[0]!==1)
      $display("AGENT3_TIMING_EVENT|event=end|rule=tRAS|channel=0|bank=1|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if ($isunknown({timing.timer_0_start,timing.timer_0_end}))
      $display("AGENT3_TIMING_EVENT|event=timer_unknown|rule=tRAS|channel=0|cycle=%0d",dut_tb_top.bus.cycle);
    previous_start[0]=timing.timer_0_start; previous_end[0]=timing.timer_0_end;
    if (timing.timer_1_start===1 && previous_start[1]!==1)
      $display("AGENT3_TIMING_EVENT|event=start|rule=tRAS|channel=1|bank=0|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if (timing.timer_1_end===1 && previous_end[1]!==1)
      $display("AGENT3_TIMING_EVENT|event=end|rule=tRAS|channel=1|bank=0|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if ($isunknown({timing.timer_1_start,timing.timer_1_end}))
      $display("AGENT3_TIMING_EVENT|event=timer_unknown|rule=tRAS|channel=1|cycle=%0d",dut_tb_top.bus.cycle);
    previous_start[1]=timing.timer_1_start; previous_end[1]=timing.timer_1_end;
    if (timing.timer_2_start===1 && previous_start[2]!==1)
      $display("AGENT3_TIMING_EVENT|event=start|rule=tRCD|channel=2|bank=1|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if (timing.timer_2_end===1 && previous_end[2]!==1)
      $display("AGENT3_TIMING_EVENT|event=end|rule=tRCD|channel=2|bank=1|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if ($isunknown({timing.timer_2_start,timing.timer_2_end}))
      $display("AGENT3_TIMING_EVENT|event=timer_unknown|rule=tRCD|channel=2|cycle=%0d",dut_tb_top.bus.cycle);
    previous_start[2]=timing.timer_2_start; previous_end[2]=timing.timer_2_end;
    if (timing.timer_3_start===1 && previous_start[3]!==1)
      $display("AGENT3_TIMING_EVENT|event=start|rule=tRCD|channel=3|bank=0|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if (timing.timer_3_end===1 && previous_end[3]!==1)
      $display("AGENT3_TIMING_EVENT|event=end|rule=tRCD|channel=3|bank=0|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if ($isunknown({timing.timer_3_start,timing.timer_3_end}))
      $display("AGENT3_TIMING_EVENT|event=timer_unknown|rule=tRCD|channel=3|cycle=%0d",dut_tb_top.bus.cycle);
    previous_start[3]=timing.timer_3_start; previous_end[3]=timing.timer_3_end;
    if (timing.timer_5_start===1 && previous_start[5]!==1)
      $display("AGENT3_TIMING_EVENT|event=start|rule=tRP|channel=5|bank=1|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if (timing.timer_5_end===1 && previous_end[5]!==1)
      $display("AGENT3_TIMING_EVENT|event=end|rule=tRP|channel=5|bank=1|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if ($isunknown({timing.timer_5_start,timing.timer_5_end}))
      $display("AGENT3_TIMING_EVENT|event=timer_unknown|rule=tRP|channel=5|cycle=%0d",dut_tb_top.bus.cycle);
    previous_start[5]=timing.timer_5_start; previous_end[5]=timing.timer_5_end;
    if (timing.timer_6_start===1 && previous_start[6]!==1)
      $display("AGENT3_TIMING_EVENT|event=start|rule=tRP|channel=6|bank=0|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if (timing.timer_6_end===1 && previous_end[6]!==1)
      $display("AGENT3_TIMING_EVENT|event=end|rule=tRP|channel=6|bank=0|cycle=%0d|vector=%s",dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
    if ($isunknown({timing.timer_6_start,timing.timer_6_end}))
      $display("AGENT3_TIMING_EVENT|event=timer_unknown|rule=tRP|channel=6|cycle=%0d",dut_tb_top.bus.cycle);
    previous_start[6]=timing.timer_6_start; previous_end[6]=timing.timer_6_end;
    end
    $display("AGENT3_TIMING_EVENT|event=refresh_state|rule=tREFI|channel=4|value=%0d|ack=%0d|reset=%0d|cycle=%0d|vector=%s",timing.refresh_4_request,timing.refresh_4_ack,dut_tb_top.bus.mon.rst_n,dut_tb_top.bus.cycle,dut_tb_top.bus.active_scenario);
  end
endmodule
