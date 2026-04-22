//------------------------------------------------------------------------------
// File        : ahb_master_transaction_sequencer.sv
// Developer   : GeorgeYang
// Description : 
// Includes 'ahb_system_configuration' for future protocol extensions.
// Employs 'uvm_event' to manage handshaking and flow control between 
// software sequences and hardware status.
//------------------------------------------------------------------------------

class ahb_master_transaction_sequencer extends uvm_sequencer #(ahb_transaction);
  `uvm_component_utils_begin(ahb_master_transaction_sequencer)
    `uvm_field_object(cfg, UVM_ALL_ON | UVM_REFERENCE | UVM_NORECORD)
  `uvm_component_utils_end
  
  uvm_event_pool           event_pool;
  uvm_event                apply_data_ready;
  ahb_system_configuration cfg;
  
  function new(string name = "ahb_master_sequencer", uvm_component parent = null);
    super.new(name, parent);
    event_pool = new("event_pool");
    apply_data_ready = event_pool.get("apply_data_ready");
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (cfg == null) begin
      if (!uvm_config_db#(ahb_system_configuration)::get(this, "", "cfg", cfg)) begin
        `uvm_warning("ahb_master_transaction_sequencer", "Configuration object 'cfg' not found, using default settings")
      end
    end
  endfunction

  virtual function void get_cfg(ref ahb_system_configuration cfg_ref);
    cfg_ref = this.cfg;
  endfunction
endclass: ahb_master_transaction_sequencer
