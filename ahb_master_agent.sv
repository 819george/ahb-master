//------------------------------------------------------------------------------
// File        : ahb_master_agent.sv
// Developer   : GeorgeYang
// Description : 
// Active/Passive Control: Utilizes 'get_is_active()' to retrieve the
// 'is_active' status from the RGM environment via 'uvm_config_db'.
// Component Instantiation: Conditionally creates the Driver and
// Sequencer only when 'is_active' is set to 'UVM_ACTIVE'.
//------------------------------------------------------------------------------

class ahb_master_agent extends uvm_agent;
  `uvm_component_utils(ahb_master_agent)

  ahb_master_transaction_sequencer sequencer;
  ahb_master_driver    driver;
  ahb_master_monitor   monitor;
  ahb_system_configuration cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(ahb_system_configuration)::get(this, "", "cfg", cfg))
      `uvm_fatal("ahb_master_agent", "Cannot get ahb_config from config_db")

    if (get_is_active() == UVM_ACTIVE) begin
      `uvm_info("build_phase", "Agent is ACTIVE, creating driver and sequencer", UVM_LOW)
      driver    = ahb_master_driver::type_id::create("driver", this);
      sequencer = ahb_master_transaction_sequencer::type_id::create("sequencer", this);
    end else
      `uvm_info("build_phase", "Agent is PASSIVE, skipping driver and sequencer", UVM_LOW)
    monitor = ahb_master_monitor::type_id::create("monitor", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (get_is_active() == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction
endclass
