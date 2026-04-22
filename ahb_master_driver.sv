//------------------------------------------------------------------------------
// File        : ahb_master_driver.sv
// Developer   : GeorgeYang
// Description : 
// Address State (1st HREADY High): Drives address/control signals.
// For 8-bit writes, maps data to the correct HWDATA byte lane based
// on address offset.
// Data State    (2nd HREADY High): Captures data phase results.
// For reads, records sampled HRDATA into the transaction object to
// complete the cycle.
//------------------------------------------------------------------------------

class ahb_master_driver extends uvm_driver #(ahb_transaction);
  `uvm_component_utils(ahb_master_driver)
  virtual ahb_master_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual ahb_master_if)::get(this, "", "ahb_if", vif))
      `uvm_fatal("build_phase", "Could not get ahb_if")
  endfunction

  virtual task run_phase(uvm_phase phase);
    // REQ tmp;
    // ahb_transaction req, rsp;
    forever begin
      // seq_item_port.get_next_item(tmp);
      // void'($cast(req, tmp));
      // `uvm_info("DRV", $sformatf("got a item \n %s", req.sprint()), UVM_LOW)
      // void'($cast(rsp, req.clone()));
      // rsp.set_sequence_id(req.get_sequence_id());
      // rsp.set_transaction_id(req.get_transaction_id());
      // drive_bus(rsp);
      // seq_item_port.item_done(rsp);
      // rsp.end_tr();

      seq_item_port.get_next_item(req);
      `ifdef UVM_DISABLE_AUTO_ITEM_RECORDING
      begin_tr(req);
      `endif
      `uvm_info("DRV", $sformatf("got a item \n %s", req.sprint()), UVM_LOW)
      drive_bus(req);
      seq_item_port.item_done();
      `ifdef UVM_DISABLE_AUTO_ITEM_RECORDING
      end_tr(req);
      `endif
      `uvm_info("DRV", $sformatf("sent a item \n %s", req.sprint()), UVM_LOW)
    end
  endtask

  task drive_bus(ahb_transaction t);
    // address state
    while(!vif.hready) @(posedge vif.hclk);

    vif.haddr  <= t.addr;
    vif.hwrite <= t.write;
    vif.hsize  <= t.size;
    vif.htrans <= 2'b10; // NONSEQ
    vif.hburst <= t.burst;

    `uvm_info("vif val", $sformatf("Time: %t | ADDR: %h | WRITE: %b | READY: %b | HRDATA: %h | HWDATA: %h", $time, vif.haddr, vif.hwrite, vif.hready, vif.hrdata, vif.hwdata), UVM_LOW)

    // data state
    @(!vif.hready)
    vif.haddr  <= 0;
    vif.hwrite <= 0;
    vif.hsize  <= 0;
    vif.htrans <= 0; // IDLE
    
    if (t.write) begin
        if (t.size == 3'b000) begin // 8-bit
            // Byte Lane
            case (t.addr[1:0])
                2'b00: vif.hwdata <= (t.data & 32'h0000_00FF);
                2'b01: vif.hwdata <= (t.data << 8)  & 32'h0000_FF00;
                2'b10: vif.hwdata <= (t.data << 16) & 32'h00FF_0000;
                2'b11: vif.hwdata <= (t.data << 24) & 32'hFF00_0000;
            endcase
        end
        else if (t.size == 3'b010) begin // 32-bit
            vif.hwdata <= t.data;
        end
    end

    `uvm_info("vif val", $sformatf("Time: %t | ADDR: %h | WRITE: %b | READY: %b | HRDATA: %h | HWDATA: %h", $time, vif.haddr, vif.hwrite, vif.hready, vif.hrdata, vif.hwdata), UVM_LOW)

    while(!vif.hready) @(posedge vif.hclk);
    if (!t.write)
      t.rdata = vif.hrdata;
  endtask
endclass