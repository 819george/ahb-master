`include "ahb_master_if.sv"

package ahb_master_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "ahb_master_configuration.sv"
  `include "ahb_system_configuration.sv"
  `include "ahb_transaction.sv"
  `include "ahb_master_driver.sv"
  `include "ahb_master_monitor.sv"
  `include "ahb_master_transaction_sequencer.sv"
  `include "ahb_master_agent.sv"

  typedef virtual ahb_master_if ahb_master_vif;
endpackage