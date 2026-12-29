# gf180mcu FABulous FPGA

This folder contains resources and examples to bring up [wsrun2-fabulous-fpga](https://github.com/mole99/wsrun1-fabulous-fpga).

The major difference to the FPGA in Run 3 (besides all the other improvements) is that the FPGA can now source one of 4 GBUFs with any of its I/Os, which can then be used as the design clock.

The following board was used: https://github.com/mole99/waferspace-main-pcb

Note: Revision v1.0.2 adds more connections from the RP2040 to the FPGA, which are useful for providing a clock.

Important Pins:

| Name         | RP GPIO | Description            |
|--------------|--------|-------------------------|
| system_clk   | GPIO0  |                         |
| system_rst   | GPIO1  | (active low)            |
| FPGA_MODE    | GPIO2  | (0=active SPI, 1=passive SPI) |
| FPGA_BUSY    | GPIO3  | Configuration module is busy |
| FPGA_MISO    | GPIO4  |                         |
| FPGA_CS_N    | GPIO5  |                         |
| FPGA_SCLK    | GPIO6  |                         |
| FPGA_MOSI    | GPIO7  |                         |
| fpga_pad[47] | GPIO8  |                         |
| fpga_pad[46] | GPIO9  |                         |
| fpga_pad[45] | GPIO10 |                         |
| fpga_pad[44] | GPIO11 |                         |
| fpga_pad[43] | GPIO12 |                         |
| fpga_pad[42] | GPIO13 |                         |
| fpga_pad[0]  | GPIO16 | Only in board revision v1.0.2 |
| fpga_pad[1]  | GPIO17 | Only in board revision v1.0.2 |
| fpga_pad[2]  | GPIO18 | Only in board revision v1.0.2 |
| fpga_pad[3]  | GPIO19 | Only in board revision v1.0.2 |
| fpga_pad[4]  | GPIO20 | Only in board revision v1.0.2 |
| fpga_pad[5]  | GPIO21 | Only in board revision v1.0.2 |

Note: `fpga_pad[x]` pins with a lower index have a closer path to the GBUFs. `fpga_pad[0]` is therefore perfect to supply the user clock.


## Compiling Bitstreams

First, install Nix.

Then, under `user_designs/` run `nix-shell`. The first time, Nix will build Yosys and nextpnr.

Afterwards run `make all` to build all bitstreams, or `make counter` to build individual ones.

You can copy the final bitstreams under `user_designs/designs/<example>/<example.bit>` to the `board/` directory.

To copy the directory structure under `board/` to the waferspace-main-pcb, run:

```
python3 -m there mkdir bitstreams
python3 -m there push board/bitstreams/* /bitstreams/
python3 -m there push board/* /
```

After restarting the board `main.py` will automatically upload the default bitstream. Adjust `main.py` to your needs or send commands via the REPL:

```
upload_bitstream("bitstreams/rgb.bit")
```

To view VGA output, plug a [Tiny VGA](https://github.com/mole99/tiny-vga) into one of the GPIO banks.
