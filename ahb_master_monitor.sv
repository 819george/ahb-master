//------------------------------------------------------------------------------
// File        : ahb_master_monitor.sv
// Developer   : GeorgeYang
// Description : 
// The monitor captures data from the previous clock cycle (Data Phase) 
// simultaneously with the address of the current clock cycle (Address Phase).
//------------------------------------------------------------------------------

class ahb_master_monitor extends uvm_monitor;
  `uvm_component_utils(ahb_master_monitor)

  virtual ahb_master_if vif;
  uvm_analysis_port #(ahb_transaction) ap;
  ahb_system_configuration cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual ahb_master_if)::get(this, "", "ahb_if", vif))
      `uvm_fatal("ahb_master_monitor", "Could not get vif")
  endfunction

  virtual task run_phase(uvm_phase phase);
    collect_transactions();
  endtask

  virtual task collect_transactions();
    ahb_transaction tr;
    ahb_transaction addr_queue[$];

    forever begin
      @(posedge vif.hclk);
      if (addr_queue.size() > 0 && vif.hready) begin
        tr = addr_queue.pop_front();
        if (tr.write) 
          tr.data = vif.hwdata;
        else
          tr.rdata = vif.hrdata;
        
        ap.write(tr);
        `uvm_info("MON", $sformatf("Time: %t | DATA: %h | Addr: %h", $time, (tr.write ? tr.data : tr.rdata), tr.addr), UVM_LOW)
      end

      if (vif.hready && vif.htrans) begin
        tr = ahb_transaction::type_id::create("tr");
        tr.addr  = vif.haddr;
        tr.write = vif.hwrite;
        tr.size  = vif.hsize;
        addr_queue.push_back(tr);
        `uvm_info("MON", $sformatf("Time: %t | DATA: %h | Addr: %h", $time, (tr.write ? tr.data : tr.rdata), tr.addr), UVM_LOW)
      end
    end
  endtask
endclass