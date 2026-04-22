class ahb_master_configuration extends uvm_object;
  `uvm_object_utils(ahb_master_configuration)

  int data_width = 32;
  int addr_width = 32;
  bit transaction_coverage_enable = 0;
  
  uvm_active_passive_enum is_active = UVM_ACTIVE;

  function new(string name = "ahb_master_configuration");
    super.new(name);
  endfunction
endclass
