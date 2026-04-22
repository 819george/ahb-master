interface ahb_master_if ();
  logic        hclk;
  logic        hresetn;
  logic [31:0] haddr;
  logic [31:0] hwdata;
  logic        hwrite;
  logic [2:0]  hsize;
  logic [2:0]  hburst;
  logic [1:0]  htrans;
  logic        hsel;

  logic [31:0] hrdata;
  logic        hready;
  logic        hresp;

  modport master_mp (
    input  hclk, hresetn, hrdata, hready, hresp,
    output haddr, hwdata, hwrite, hsize, hburst, htrans, hsel
  );

  modport monitor_mp (
    input hclk, hresetn, haddr, hwdata, hwrite, hsize, hburst, htrans, hsel, hrdata, hready, hresp
  );
endinterface
