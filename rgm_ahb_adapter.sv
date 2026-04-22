class rgm_ahb_adapter extends uvm_reg_adapter;
  `uvm_object_utils(rgm_ahb_adapter)
  ahb_master_configuration cfg;

  function new(string name = "rgm_ahb_adapter");
    super.new(name);
    // provides_responses = 1;
  endfunction

  function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
    ahb_transaction ahb_tr = ahb_transaction::type_id::create("ahb_tr");
    
    ahb_tr.addr  = rw.addr;
    ahb_tr.write = (rw.kind == UVM_WRITE);
    ahb_tr.burst = 3'b000;

    if (rw.n_bits == 8) begin
        ahb_tr.size = 3'b000;
        ahb_tr.data = rw.data[7:0];
    end
    else begin
        ahb_tr.size = 3'b010;
        ahb_tr.data = rw.data;
    end

    if (rw.kind == UVM_WRITE) $display("[RegModel] @ %08t UVM_WRITE    Data:%2h(%08h)", $time, rw.data, rw.addr);
    
    return ahb_tr;
  endfunction

  function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
    ahb_transaction ahb_tr;
    if (!$cast(ahb_tr, bus_item)) begin
        `uvm_fatal("CASTFAIL", "Provided bus_item is not of the correct type");
        return;
    end
    rw.kind   = (ahb_tr.write) ? UVM_WRITE : UVM_READ;
    rw.addr   = ahb_tr.addr;
    rw.data   = ahb_tr.rdata;
    rw.status = UVM_IS_OK;

    if (rw.kind == UVM_READ) $display("[RegModel] @ %08t UVM_READ     Data:%2h(%08h)", $time, rw.data, rw.addr);
  endfunction
endclass