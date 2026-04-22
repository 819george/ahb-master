class ahb_transaction extends uvm_sequence_item;
  
  rand logic [31:0] addr;
  rand logic [31:0] data;
  rand logic        write;
  rand logic [2:0]  size;
  rand logic [2:0]  burst; 
  
  logic [31:0]      rdata;
  logic             resp;

  `uvm_object_utils_begin(ahb_transaction)
    `uvm_field_int(addr,  UVM_ALL_ON)
    `uvm_field_int(data,  UVM_ALL_ON)
    `uvm_field_int(write, UVM_ALL_ON)
    `uvm_field_int(size,  UVM_ALL_ON)
    `uvm_field_int(burst, UVM_ALL_ON)
    `uvm_field_int(rdata, UVM_ALL_ON | UVM_NOPACK)
    `uvm_field_int(resp,  UVM_ALL_ON | UVM_NOPACK)
  `uvm_object_utils_end

  constraint c_single_burst { burst == 3'b000; }

  constraint c_aligned_addr {
    if (size == 2) addr[1:0] == 2'b00;
    if (size == 1) addr[0]   == 1'b0;
  }

  function new(string name = "ahb_transaction");
    super.new(name);
  endfunction
endclass
