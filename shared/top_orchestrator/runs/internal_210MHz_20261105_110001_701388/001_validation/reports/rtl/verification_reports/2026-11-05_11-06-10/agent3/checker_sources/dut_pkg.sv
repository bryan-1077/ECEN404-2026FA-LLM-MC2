`timescale 1ns/1ps
package dut_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    localparam int BANK_W=2, ADDR_W=4, DATA_W=32;
    localparam int BANKS=4, ROW_W=2, COL_W=2, DEPTH=4;
    localparam bit OPEN_PAGE=1, REFRESH_ENABLED=1;
    localparam bit TRRD_ENABLED=1, TFAW_ENABLED=1;
    localparam int TRRD=6, TFAW=40, ACT_LIMIT=4, REFI=12480;
    localparam int MAX_WAIT=260480;
    typedef bit [BANK_W+ADDR_W-1:0] location_t;

    class dut_item extends uvm_sequence_item;
        `uvm_object_utils(dut_item)
        bit [BANK_W-1:0] bank;
        bit [ADDR_W-1:0] address;
        bit [DATA_W-1:0] data;
        bit is_write;
        int unsigned identity;
        // 0=request, 1=idle, 2=reset, 3=drain. These are sequence controls,
        // not production transactions or RTL transaction IDs.
        int kind=0, cycles=1;
        string scenario;
        bit during_refresh=0;
        function new(string name="dut_item"); super.new(name); endfunction
    endclass

    class dut_sample extends uvm_sequence_item;
        `uvm_object_utils(dut_sample)
        logic reset_n, valid, ready, response_valid, is_write;
        logic [BANK_W-1:0] bank;
        logic [ADDR_W-1:0] address;
        logic [DATA_W-1:0] data, response_data;
        int cycle;
        string scenario;
        function new(string name="dut_sample"); super.new(name); endfunction
    endclass

    class dut_driver extends uvm_driver#(dut_item);
        `uvm_component_utils(dut_driver)
        virtual dut_if vif;
        function new(string name, uvm_component parent); super.new(name,parent); endfunction
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual dut_if)::get(this,"","vif",vif))
                `uvm_fatal("SYSTEM_VIF", "Missing controller interface")
        endfunction
        task run_phase(uvm_phase phase);
            dut_item current;
            int elapsed=0, quiet=0;
            current=null;
            forever begin
                @(negedge vif.clk);
                if (current==null) begin
                    seq_item_port.try_next_item(current);
                    elapsed=0; quiet=0;
                end
                vif.txn_valid <= 0;
                vif.rst_n <= 1;
                if (current!=null) begin
                    vif.active_scenario=current.scenario;
                    if (current.kind==2) vif.rst_n<=0;
                    else if (current.kind==0) begin
                        vif.txn_valid<=1;
                        vif.txn_bank<=current.bank;
                        vif.txn_addr<=current.address;
                        vif.txn_is_write<=current.is_write;
                        vif.txn_wdata<=current.data;
                    end
                end
                @(vif.mon);
                #1ns; // Allow the independently sampled monitor/scoreboard to publish its ledger.
                if (current!=null) begin
                    elapsed++;
                    if (current.kind==3) begin
                        if (vif.outstanding==0 && vif.pending_responses==0) quiet++;
                        else quiet=0;
                    end
                    if ((current.kind==0 && vif.mon.txn_valid===1 && vif.mon.txn_ready===1) ||
                        ((current.kind==1 || current.kind==2) && elapsed>=current.cycles) ||
                        (current.kind==3 && quiet>=2)) begin
                        seq_item_port.item_done(); current=null;
                    end else if (elapsed>=MAX_WAIT) begin
                        `uvm_fatal("SYSTEM_DRIVER_TIMEOUT", "Request acceptance/drain timed out; checker is unchanged")
                    end
                end
            end
        endtask
    endclass

    class dut_monitor extends uvm_component;
        `uvm_component_utils(dut_monitor)
        virtual dut_if vif;
        uvm_analysis_port#(dut_sample) ap;
        function new(string name, uvm_component parent); super.new(name,parent); ap=new("ap",this); endfunction
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual dut_if)::get(this,"","vif",vif))
                `uvm_fatal("SYSTEM_VIF", "Missing controller monitor interface")
        endfunction
        task run_phase(uvm_phase phase);
            dut_sample sample;
            forever begin
                @(vif.mon);
                vif.cycle++;
                if (vif.mon.rst_n===0) vif.epoch_cycle=0;
                else vif.epoch_cycle++;
                sample=dut_sample::type_id::create("sample");
                sample.cycle=vif.cycle; sample.scenario=vif.active_scenario;
                sample.reset_n=vif.mon.rst_n; sample.valid=vif.mon.txn_valid; sample.ready=vif.mon.txn_ready;
                sample.bank=vif.mon.txn_bank; sample.address=vif.mon.txn_addr;
                sample.is_write=vif.mon.txn_is_write; sample.data=vif.mon.txn_wdata;
                sample.response_valid=vif.mon.rsp_valid; sample.response_data=vif.mon.rsp_rdata;
                ap.write(sample);
            end
        endtask
    endclass

    class dut_scoreboard extends uvm_component;
        `uvm_component_utils(dut_scoreboard)
        virtual dut_if vif;
        uvm_analysis_imp#(dut_sample,dut_scoreboard) analysis_export;
        bit [DATA_W-1:0] reference_memory[location_t];
        dut_item slots[int];
        dut_item active, response_request;
        dut_item held_request;
        bit [DATA_W-1:0] expected_response;
        bit response_pending=0, in_reset=0, holding=0, finalized=0;
        bit row_valid[int], banks_written[int];
        bit [ROW_W-1:0] rows[int];
        int row_check_bank=-1, expected_response_cycle=0;
        int act_cycles[$];
        int last_act=-1, reset_edges=0;
        int presented=0, accepted=0, dispatched=0, completed=0, cancelled=0;
        int queued=0, max_outstanding=0, max_queued=0, duplicates=0;
        int reads_checked=0, data_mismatches=0, pass_count=0, fail_count=0;
        int backpressure_cycles=0, consecutive_accepts=0, previous_accept=-2;
        int saturation_cycles=0, simultaneous_completion_accept=0;
        int refresh_traffic=0, row_hit_events=0, row_miss_events=0, row_closed_events=0;
        int trrd_boundary_hits=0, tfaw_window_stress=0;
        int checks[string], failures[string];
        string requirement_ids[$];
        int current_cycle;
        string current_scenario;
        function new(string name, uvm_component parent);
            super.new(name,parent); analysis_export=new("analysis_export",this);
            requirement_ids.push_back("SYS-REQ-001"); checks["SYS-REQ-001"]=0; failures["SYS-REQ-001"]=0;
            requirement_ids.push_back("SYS-REQ-002"); checks["SYS-REQ-002"]=0; failures["SYS-REQ-002"]=0;
            requirement_ids.push_back("SYS-REQ-003"); checks["SYS-REQ-003"]=0; failures["SYS-REQ-003"]=0;
            requirement_ids.push_back("SYS-REQ-004"); checks["SYS-REQ-004"]=0; failures["SYS-REQ-004"]=0;
            requirement_ids.push_back("SYS-REQ-005"); checks["SYS-REQ-005"]=0; failures["SYS-REQ-005"]=0;
            requirement_ids.push_back("SYS-REQ-006"); checks["SYS-REQ-006"]=0; failures["SYS-REQ-006"]=0;
            requirement_ids.push_back("SYS-REQ-007"); checks["SYS-REQ-007"]=0; failures["SYS-REQ-007"]=0;
            requirement_ids.push_back("SYS-REQ-008"); checks["SYS-REQ-008"]=0; failures["SYS-REQ-008"]=0;
            requirement_ids.push_back("SYS-REQ-009"); checks["SYS-REQ-009"]=0; failures["SYS-REQ-009"]=0;
            requirement_ids.push_back("SYS-REQ-010"); checks["SYS-REQ-010"]=0; failures["SYS-REQ-010"]=0;
            requirement_ids.push_back("SYS-REQ-011"); checks["SYS-REQ-011"]=0; failures["SYS-REQ-011"]=0;
            requirement_ids.push_back("SYS-REQ-012"); checks["SYS-REQ-012"]=0; failures["SYS-REQ-012"]=0;
            requirement_ids.push_back("SYS-REQ-013"); checks["SYS-REQ-013"]=0; failures["SYS-REQ-013"]=0;
            requirement_ids.push_back("SYS-REQ-014"); checks["SYS-REQ-014"]=0; failures["SYS-REQ-014"]=0;
            requirement_ids.push_back("SYS-REQ-015"); checks["SYS-REQ-015"]=0; failures["SYS-REQ-015"]=0;
        endfunction
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual dut_if)::get(this,"","vif",vif))
                `uvm_fatal("SYSTEM_VIF", "Missing scoreboard interface")
        endfunction
        function location_t location(bit [BANK_W-1:0] bank, bit [ADDR_W-1:0] address);
            return {bank,address};
        endfunction
        function dut_item request_from_sample(dut_sample sample);
            dut_item item=new("observed_request");
            item.bank=sample.bank; item.address=sample.address; item.is_write=sample.is_write;
            item.data=sample.data; item.scenario=sample.scenario; item.identity=accepted+1;
            return item;
        endfunction
        function int outstanding_count();
            return queued + ((active!=null) ? 1 : 0) + (response_pending ? 1 : 0);
        endfunction
        function void check_requirement(string id, bit condition, string expected, string observed);
            if (!checks.exists(id)) return;
            checks[id]++;
            $display("AGENT2_REQ_EVIDENCE|%s|%s|cycle=%0d|expected=%s|observed=%s",id,current_scenario,current_cycle,expected,observed);
            if (condition) pass_count++;
            else begin
                failures[id]++; fail_count++;
                $display("AGENT2_SYSTEM_FAILURE|scenario=%s|cycle=%0d|requirement=%s|expected=%s|observed=%s|outstanding=%0d",
                         current_scenario,current_cycle,id,expected,observed,outstanding_count());
                `uvm_error("SYSTEM_CHECK", $sformatf("%s expected %s observed %s",id,expected,observed))
            end
        endfunction
        function void event_log(string event_name, dut_item item, bit [DATA_W-1:0] data, int ready=1, int valid=1);
            $display("AGENT2_SYSTEM_EVENT|event=%s|cycle=%0d|scenario=%s|id=%0d|bank=%0d|address=%0d|write=%0d|data=%h|ready=%0d|valid=%0d",
                     event_name,current_cycle,current_scenario,item.identity,item.bank,item.address,item.is_write,data,ready,valid);
        endfunction
        function void write(dut_sample sample);
            dut_item item;
            location_t key;
            int slot, free_slot, row;
            bit predicted_hit, predicted_miss, identity_ok;
            bit [BANKS-1:0] expected_bank_commands;
            current_cycle=sample.cycle; current_scenario=sample.scenario;
            if (sample.reset_n===0) begin
                if (!in_reset) begin
                    cancelled+=outstanding_count();
                    $display("AGENT2_SYSTEM_EVENT|event=reset|cycle=%0d|scenario=%s",current_cycle,current_scenario);
                    slots.delete(); queued=0; active=null; response_request=null; response_pending=0;
                    reference_memory.delete(); row_valid.delete(); rows.delete(); banks_written.delete();
                    act_cycles.delete(); last_act=-1; row_check_bank=-1; holding=0;
                    reset_edges=0;
                end
                in_reset=1; reset_edges++;
                if (reset_edges>=2) begin
                    check_requirement("SYS-REQ-001", sample.response_valid===0 && sample.ready===0 && vif.mon.service_pending===0 && vif.mon.queue_empty===1,
                            "reset idle, no response/acceptance, empty queue", $sformatf("rsp=%b ready=%b pending=%b empty=%b",sample.response_valid,sample.ready,vif.mon.service_pending,vif.mon.queue_empty));
                end
                vif.outstanding=0; vif.pending_responses=0;
                return;
            end
            in_reset=0;
            // Compare consuming-edge DUT state against the prior independent
            // ledger before applying this edge's dispatch/completion/acceptance.
            if (sample.valid===1 || sample.response_valid===1 || outstanding_count()>0 || vif.mon.service_pending!==0)
                check_requirement("SYS-REQ-004",vif.mon.service_pending===(active!=null) &&
                        vif.mon.queue_empty===(queued==0) && vif.mon.queue_full===(queued==DEPTH),
                        $sformatf("service pending=%0d queue empty=%0d full=%0d",active!=null,queued==0,queued==DEPTH),
                        $sformatf("pending=%b empty=%b full=%b",vif.mon.service_pending,vif.mon.queue_empty,vif.mon.queue_full));
            if (vif.mon.dispatch===1 && vif.mon.completion===1)
                check_requirement("SYS-REQ-004",0,"one service slot cannot dispatch and complete at the same edge","simultaneous dispatch/completion");
            if (row_check_bank>=0) begin
                check_requirement("SYS-REQ-011", vif.mon.row_open[row_check_bank]===row_valid[row_check_bank] &&
                        (!row_valid[row_check_bank] || vif.mon.open_rows[row_check_bank*ROW_W +: ROW_W]===rows[row_check_bank]),
                        $sformatf("bank=%0d open=%0d row=%0d",row_check_bank,row_valid[row_check_bank],rows[row_check_bank]),
                        $sformatf("open=%b row=%h",vif.mon.row_open[row_check_bank],vif.mon.open_rows[row_check_bank*ROW_W +: ROW_W]));
                row_check_bank=-1;
            end
            // Registered read responses are associated with the previous read
            // service, not with the oldest accepted request.
            if (sample.response_valid===1) begin
                check_requirement("SYS-REQ-005", response_pending, "one pending dispatched read response", $sformatf("pending=%0d",response_pending));
                if (!response_pending) begin
                    duplicates++;
                    item=new("unexpected_response"); item.identity=0;
                    event_log("response",item,sample.response_data);
                end
                else begin
                    reads_checked++;
                    check_requirement("SYS-REQ-006", sample.response_data===expected_response,
                            $sformatf("id=%0d bank=%0d address=%0d data=%h",response_request.identity,response_request.bank,response_request.address,expected_response),
                            $sformatf("data=%h",sample.response_data));
                    if (sample.response_data!==expected_response) data_mismatches++;
                    if (response_request.scenario=="reset_cleared_memory")
                        check_requirement("SYS-REQ-001",sample.response_data==='0 && expected_response==='0,
                                "post-reset memory readback is zero",$sformatf("reference=%h response=%h",expected_response,sample.response_data));
                    if (response_request.during_refresh)
                        check_requirement("SYS-REQ-012",sample.response_data===expected_response,
                                $sformatf("refresh-tagged read id=%0d returns reference=%h",response_request.identity,expected_response),
                                $sformatf("response=%h",sample.response_data));
                    if (banks_written.num()>1)
                        check_requirement("SYS-REQ-008", sample.response_data===expected_response,
                                $sformatf("independent bank=%0d memory=%h",response_request.bank,expected_response),$sformatf("response=%h",sample.response_data));
                    event_log("response",response_request,sample.response_data);
                    completed++;
                    response_pending=0; response_request=null;
                end
            end else if (response_pending && current_cycle>=expected_response_cycle) begin
                check_requirement("SYS-REQ-006",0,"read response on the registered completion cycle","missing response");
            end
            if (vif.mon.completion===1) begin
                check_requirement("SYS-REQ-005", active!=null,"one independently dispatched active service",$sformatf("active=%0d",active!=null));
                if (active==null) begin
                    duplicates++; item=new("unexpected_completion"); item.identity=0;
                    item.bank=vif.mon.service_bank; item.address=vif.mon.service_addr;
                    item.is_write=vif.mon.service_write; item.data=vif.mon.service_data;
                    event_log("completed",item,item.data);
                end
                else begin
                    identity_ok=(vif.mon.service_bank===active.bank && vif.mon.service_addr===active.address &&
                                 vif.mon.service_write===active.is_write && vif.mon.service_data===active.data);
                    check_requirement("SYS-REQ-007",identity_ok,
                            $sformatf("id=%0d bank=%0d address=%0d write=%0d data=%h",active.identity,active.bank,active.address,active.is_write,active.data),
                            $sformatf("bank=%0d address=%0d write=%b data=%h",vif.mon.service_bank,vif.mon.service_addr,vif.mon.service_write,vif.mon.service_data));
                    item=new("service_event"); item.identity=active.identity;
                    item.bank=vif.mon.service_bank; item.address=vif.mon.service_addr;
                    item.is_write=vif.mon.service_write; item.data=vif.mon.service_data;
                    event_log("completed",item,item.data);
                    key=location(active.bank,active.address);
                    if (active.is_write) begin
                        reference_memory[key]=active.data; banks_written[active.bank]=1; completed++;
                    end else begin
                        check_requirement("SYS-REQ-005",!response_pending,"empty response association slot",$sformatf("pending=%0d",response_pending));
                        response_request=active;
                        expected_response=reference_memory.exists(key) ? reference_memory[key] : '0;
                        response_pending=1; expected_response_cycle=current_cycle+1;
                    end
                    row_valid[active.bank]=OPEN_PAGE;
                    rows[active.bank]=OPEN_PAGE ? ROW_W'(active.address >> COL_W) : '0;
                    row_check_bank=int'(active.bank);
                    if (active.during_refresh && active.is_write)
                        check_requirement("SYS-REQ-012",identity_ok,"refresh-tagged accepted request completed once",$sformatf("completed id=%0d identity_ok=%0d",active.identity,identity_ok));
                    if (sample.valid===1 && sample.ready===1) simultaneous_completion_accept++;
                    active=null;
                end
            end
            // Consume the old queue slot before allocating a simultaneous new
            // host acceptance, matching the documented lowest-free-slot queue.
            free_slot=-1;
            for (int index=0; index<DEPTH; index++)
                if (!slots.exists(index) && free_slot<0) free_slot=index;
            if (vif.mon.dispatch===1) begin
                slot=int'(vif.mon.slot);
                check_requirement("SYS-REQ-004", slots.exists(slot) && active==null,"dispatch from an accepted queue slot with idle service",
                        $sformatf("slot=%0d present=%0d active=%0d",slot,slots.exists(slot),active!=null));
                check_requirement("SYS-REQ-005", slots.exists(slot) && active==null,"unique accepted dispatch",$sformatf("slot=%0d",slot));
                if (!slots.exists(slot) || active!=null) begin
                    duplicates++; item=new("unexpected_dispatch"); item.identity=0;
                    item.bank=vif.mon.selected_bank; item.address=vif.mon.selected_addr;
                    item.is_write=vif.mon.selected_write; item.data=vif.mon.selected_data;
                    event_log("dispatched",item,item.data);
                end
                else begin
                    active=slots[slot]; slots.delete(slot); queued--; dispatched++;
                    identity_ok=(vif.mon.selected_bank===active.bank && vif.mon.selected_addr===active.address &&
                                 vif.mon.selected_write===active.is_write && vif.mon.selected_data===active.data);
                    check_requirement("SYS-REQ-007",identity_ok,
                            $sformatf("id=%0d bank=%0d address=%0d write=%0d data=%h",active.identity,active.bank,active.address,active.is_write,active.data),
                            $sformatf("bank=%0d address=%0d write=%b data=%h",vif.mon.selected_bank,vif.mon.selected_addr,vif.mon.selected_write,vif.mon.selected_data));
                    item=new("dispatch_event"); item.identity=active.identity;
                    item.bank=vif.mon.selected_bank; item.address=vif.mon.selected_addr;
                    item.is_write=vif.mon.selected_write; item.data=vif.mon.selected_data;
                    event_log("dispatched",item,item.data);
                    row=int'(active.address >> COL_W);
                    predicted_hit=row_valid.exists(active.bank) && row_valid[active.bank] && rows[active.bank]==ROW_W'(row);
                    predicted_miss=row_valid.exists(active.bank) && row_valid[active.bank] && !predicted_hit;
                    expected_bank_commands='0;
                    if (!predicted_hit) expected_bank_commands[active.bank]=1;
                    check_requirement("SYS-REQ-007",vif.mon.bank_commands===expected_bank_commands,
                            $sformatf("bank command routing=%b",expected_bank_commands),$sformatf("actual=%b",vif.mon.bank_commands));
                    if (predicted_hit) begin
                        row_hit_events++;
                        check_requirement("SYS-REQ-009",vif.mon.row_hit===1 && vif.mon.act===0,"same-row hit without ACT",
                                $sformatf("hit=%b act=%b",vif.mon.row_hit,vif.mon.act));
                    end else if (predicted_miss) begin
                        row_miss_events++;
                        check_requirement("SYS-REQ-010",vif.mon.row_miss===1 && vif.mon.act===1,"row replacement miss with ACT",
                                $sformatf("miss=%b act=%b",vif.mon.row_miss,vif.mon.act));
                    end else begin
                        row_closed_events++;
                        check_requirement("SYS-REQ-011",vif.mon.row_closed===1,"closed-row access",$sformatf("closed=%b",vif.mon.row_closed));
                    end
                end
            end
            if (holding) begin
                identity_ok=(sample.valid===1 && sample.bank===held_request.bank && sample.address===held_request.address &&
                             sample.is_write===held_request.is_write && sample.data===held_request.data);
                check_requirement("SYS-REQ-003",identity_ok,"held host request stable until acceptance",$sformatf("valid=%b stable=%0d",sample.valid,identity_ok));
            end
            if (sample.valid===1) begin
                if (!holding) begin
                    presented++; held_request=request_from_sample(sample);
                    event_log("presented",held_request,sample.data,int'(sample.ready),1);
                end
                if (sample.ready===1) begin
                    item=request_from_sample(sample);
                    check_requirement("SYS-REQ-002",sample.valid===1 && sample.ready===1 && item.bank<BANKS,
                            "ready/valid handshake with valid bank",$sformatf("valid=%b ready=%b bank=%0d",sample.valid,sample.ready,item.bank));
                    accepted++; item.identity=accepted;
                    event_log("accepted",item,sample.data,1,1);
                    if (current_cycle==previous_accept+1) consecutive_accepts++;
                    previous_accept=current_cycle;
                    if (free_slot<0 && vif.mon.dispatch===1) free_slot=int'(vif.mon.slot);
                    check_requirement("SYS-REQ-004",free_slot>=0,"free or simultaneously dequeued queue slot",$sformatf("slot=%0d",free_slot));
                    if (free_slot>=0) begin slots[free_slot]=item; queued++; end
                    holding=0;
                end else begin
                    backpressure_cycles++; holding=1;
                    if (queued==DEPTH) saturation_cycles++;
                end
            end else holding=0;
            if (REFRESH_ENABLED && vif.mon.refresh===1 && outstanding_count()>0) begin
                refresh_traffic++;
                foreach (slots[index]) slots[index].during_refresh=1;
                if (active!=null) active.during_refresh=1;
                if (response_pending) response_request.during_refresh=1;
                if (vif.mon.dispatch!==0)
                    check_requirement("SYS-REQ-012",0,"refresh blocks new transaction dispatch while preserving accepted work",
                            $sformatf("dispatch=%b outstanding=%0d",vif.mon.dispatch,outstanding_count()));
            end
            if (vif.mon.act===1) begin
                if (TRRD_ENABLED && last_act>=0) begin
                    check_requirement("SYS-REQ-013",current_cycle-last_act>=TRRD,$sformatf("ACT spacing >=%0d",TRRD),$sformatf("spacing=%0d",current_cycle-last_act));
                    if (current_cycle-last_act==TRRD) trrd_boundary_hits++;
                end
                while (act_cycles.size()>0 && current_cycle-act_cycles[0]>=TFAW) void'(act_cycles.pop_front());
                if (TFAW_ENABLED && act_cycles.size()>0) begin
                    check_requirement("SYS-REQ-014",act_cycles.size()+1<=ACT_LIMIT,$sformatf("ACTs in %0d-cycle window <=%0d",TFAW,ACT_LIMIT),$sformatf("ACTs=%0d",act_cycles.size()+1));
                    tfaw_window_stress++;
                end
                act_cycles.push_back(current_cycle); last_act=current_cycle;
            end
            if (sample.valid===1 || sample.response_valid===1 || vif.mon.dispatch===1 || vif.mon.completion===1 || outstanding_count()>0)
                check_requirement("SYS-REQ-004",accepted==completed+cancelled+outstanding_count(),
                        $sformatf("accepted=%0d",accepted),$sformatf("completed=%0d cancelled=%0d outstanding=%0d",completed,cancelled,outstanding_count()));
            vif.outstanding=outstanding_count(); vif.pending_responses=response_pending ? 1 : 0;
            if (vif.outstanding>max_outstanding) max_outstanding=vif.outstanding;
            if (queued>max_queued) max_queued=queued;
        endfunction
        function void finalize();
            string status;
            if (finalized) return;
            finalized=1; current_scenario="final_drain";
            check_requirement("SYS-REQ-015",accepted>0 && accepted==completed+cancelled && outstanding_count()==0 && !holding &&
                    vif.mon.service_pending===0 && vif.mon.queue_empty===1 && vif.mon.rsp_valid===0,
                    $sformatf("accepted=%0d completed+cancelled=%0d outstanding=0",accepted,completed+cancelled),
                    $sformatf("accepted=%0d completed=%0d cancelled=%0d outstanding=%0d held=%0d pending=%b empty=%b rsp=%b",
                            accepted,completed,cancelled,outstanding_count(),holding,vif.mon.service_pending,vif.mon.queue_empty,vif.mon.rsp_valid));
            foreach (requirement_ids[index]) begin
                status=failures[requirement_ids[index]]>0 ? "FAIL" : (checks[requirement_ids[index]]>0 ? "PASS" : "NOT_TESTED");
                $display("AGENT2_REQ_COUNTS|%s|%0d|%0d",requirement_ids[index],checks[requirement_ids[index]],failures[requirement_ids[index]]);
                $display("AGENT2_REQ|%s|%s|executable controller comparisons; zero checks means unexercised",requirement_ids[index],status);
            end
            $display("SCOREBOARD PASS=%0d FAIL=%0d",pass_count,fail_count);
            $display("AGENT2_SYSTEM_TRAFFIC|presented=%0d|accepted=%0d|dispatched=%0d|completed=%0d|cancelled_by_reset=%0d|outstanding=%0d|duplicated=%0d|responses_checked=%0d|data_mismatches=%0d",
                     presented,accepted,dispatched,completed,cancelled,outstanding_count(),duplicates,reads_checked,data_mismatches);
            $display("AGENT2_SYSTEM_COVERAGE|consecutive_accepts=%0d|backpressure_cycles=%0d|saturation_cycles=%0d|max_outstanding=%0d|max_queued=%0d|completion_and_accept=%0d|row_hits=%0d|row_misses=%0d|row_closed=%0d|refresh_traffic=%0d|trrd_boundary_hits=%0d|tfaw_window_stress=%0d",
                     consecutive_accepts,backpressure_cycles,saturation_cycles,max_outstanding,max_queued,simultaneous_completion_accept,row_hit_events,row_miss_events,row_closed_events,refresh_traffic,trrd_boundary_hits,tfaw_window_stress);
            $display("AGENT2_SYSTEM_END|cycle=%0d",current_cycle);
        endfunction
    endclass

    class dut_sequence extends uvm_sequence#(dut_item);
        `uvm_object_utils(dut_sequence)
        virtual dut_if vif;
        bit tested_locations[location_t];
        function new(string name="dut_sequence"); super.new(name); endfunction
        task control(int kind,int cycles,string scenario);
            dut_item item=dut_item::type_id::create("control");
            start_item(item); item.kind=kind; item.cycles=cycles; item.scenario=scenario; finish_item(item);
        endtask
        task request(bit write_request,int bank,bit [ADDR_W-1:0] address,bit [DATA_W-1:0] data,string scenario);
            dut_item item=dut_item::type_id::create("host_request");
            start_item(item); item.kind=0; item.is_write=write_request; item.bank=BANK_W'(bank);
            item.address=ADDR_W'(address); item.data=data; item.scenario=scenario; finish_item(item);
            tested_locations[{item.bank,item.address}]=1;
        endtask
        task body();
            bit [ADDR_W-1:0] address, row_address;
            control(2,4,"reset_idle"); control(1,3,"reset_idle");
            request(1,0,0,DATA_W'('h1234),"single_write"); control(3,1,"single_write_drain");
            request(0,0,0,'0,"write_readback"); control(3,1,"readback_drain");
            for (int iteration=0;iteration<8;iteration++) request(0,0,0,'0,"repeated_reads_row_hit");
            control(3,1,"repeated_reads_drain");
            // A burst holds only for ready, not service completion. Writes and
            // reads intentionally overlap; expectations follow observed service.
            for (int iteration=0;iteration<DEPTH*8+16;iteration++) begin
                address=ADDR_W'(iteration);
                request(1,iteration%BANKS,address,DATA_W'(iteration+'h2000),"queue_saturation_repeated_writes");
            end
            control(3,1,"write_burst_drain");
            for (int bank=0;bank<BANKS;bank++) begin
                for (int column=0;column<(COL_W>=5 ? 32 : (1 << COL_W));column++)
                    request(1,bank,column,DATA_W'('h4000+bank*257+column),"bank_isolation_same_row");
            end
            control(3,1,"bank_write_barrier");
            for (int bank=0;bank<BANKS;bank++)
                for (int column=0;column<(COL_W>=5 ? 32 : (1 << COL_W));column++) request(0,bank,column,'0,"bank_isolation_readback");
            control(3,1,"bank_readback_drain");
            for (int iteration=0;iteration<DEPTH*8+32;iteration++) begin
                row_address=(ADDR_W'(iteration/BANKS) << COL_W) | (ADDR_W'(iteration) & ((ADDR_W'(1) << COL_W)-1));
                request(iteration%3!=0,iteration%BANKS,row_address,DATA_W'('h6000+iteration),"alternating_bank_row_replacement_timing");
            end
            control(3,1,"timing_drain");
            // Reset while requests are queued or in service, then verify cleared
            // memory through responses rather than hierarchical DUT memory reads.
            for (int iteration=0;iteration<DEPTH+1;iteration++)
                request(1,iteration%BANKS,iteration,DATA_W'('h9000+iteration),"reset_outstanding_setup");
            control(2,4,"reset_outstanding"); control(1,3,"post_reset_idle");
            for (int bank=0;bank<BANKS;bank++) request(0,bank,0,'0,"reset_cleared_memory");
            control(3,1,"post_reset_read_drain");
            if (REFRESH_ENABLED) begin
                while (vif.epoch_cycle < REFI-(DEPTH*4+32)) @(vif.mon);
                for (int iteration=0;iteration<DEPTH*8+64;iteration++)
                    request(iteration%3!=0,iteration%BANKS,iteration,DATA_W'('ha000+iteration),"traffic_around_refresh");
                control(3,1,"refresh_traffic_drain");
            end
            for (int iteration=0;iteration<256;iteration++)
                request(iteration%3!=0,(iteration*7)%BANKS,ADDR_W'(iteration*13),DATA_W'('hc000+iteration),"long_mixed_traffic");
            control(3,1,"mixed_write_barrier");
            // General reference memory covers every tested bank/address. These
            // reads have no handcrafted expected-data table in the sequence.
            foreach (tested_locations[key])
                request(0,int'(key >> ADDR_W),ADDR_W'(key),'0,"final_reference_readback");
            control(3,1,"final_drain");
        endtask
    endclass

    // BEGIN SYSTEM UVM INFRASTRUCTURE
    // The LLM generates/adapts this topology; the runtime checker above and
    // the test lifecycle below are protected by the system integrity audit.
    class dut_sequencer extends uvm_sequencer#(dut_item);
        `uvm_component_utils(dut_sequencer)
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction
    endclass

    class dut_agent extends uvm_agent;
        `uvm_component_utils(dut_agent)
        dut_driver driver;
        dut_sequencer sequencer;
        dut_monitor monitor;
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            driver = dut_driver::type_id::create("driver", this);
            sequencer = dut_sequencer::type_id::create("sequencer", this);
            monitor = dut_monitor::type_id::create("monitor", this);
        endfunction
        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            driver.seq_item_port.connect(sequencer.seq_item_export);
        endfunction
    endclass

    class dut_env extends uvm_env;
        `uvm_component_utils(dut_env)
        dut_agent agent;
        dut_scoreboard scoreboard;
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agent = dut_agent::type_id::create("agent", this);
            scoreboard = dut_scoreboard::type_id::create("scoreboard", this);
        endfunction
        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agent.monitor.ap.connect(scoreboard.analysis_export);
        endfunction
    endclass

    class dut_test extends uvm_test;
        `uvm_component_utils(dut_test)
        dut_env env;
        virtual dut_if vif;
        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            env = dut_env::type_id::create("env", this);
            if (!uvm_config_db#(virtual dut_if)::get(this, "", "vif", vif))
                `uvm_fatal("SYSTEM_VIF", "Missing test interface")
        endfunction
        task run_phase(uvm_phase phase);
            dut_sequence sequence_instance;
            sequence_instance = dut_sequence::type_id::create("system_sequence");
            phase.raise_objection(this);
            sequence_instance.vif = vif;
            sequence_instance.start(env.agent.sequencer);
            env.scoreboard.finalize();
            if (env.scoreboard.fail_count > 0)
                `uvm_fatal("SYSTEM_FAILED", "Controller comparisons failed; checker is unchanged")
            phase.drop_objection(this);
        endtask
    endclass
    // END SYSTEM UVM INFRASTRUCTURE
endpackage
