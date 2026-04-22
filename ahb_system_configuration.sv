class ahb_system_configuration extends uvm_object;
  `uvm_object_utils(ahb_system_configuration)

  int num_masters = 1;
  int num_slaves  = 0;
  bit ahb_lite    = 1;
  bit system_monitor_enable = 0;
  bit common_clock_mode = 0;
  bit common_reset_mode = 0;

  ahb_master_configuration master_cfg[];

  function new(string name = "ahb_system_configuration");
    super.new(name);
  endfunction

  virtual function void create_sub_cfgs(int m_count, int s_count);
    this.num_masters = m_count;
    this.num_slaves  = s_count;
    
    master_cfg = new[m_count];
    for (int i = 0; i < m_count; i++) begin
      master_cfg[i] = ahb_master_configuration::type_id::create($sformatf("master_cfg[%0d]", i));
    end
  endfunction
endclass
