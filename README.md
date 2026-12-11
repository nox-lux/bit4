# bit4 : a 4-bit calculator (schematic + verilog)

(view project timeline [here](timeline.md))

> bit4 is a simple 4-bit computer made from scratch. it is capable of adding and subtracting numbers (for now).  
> the schematic was designed in [Digital](https://github.com/hneemann/digital).  
> the current model is being tested on the Vicharak Shrike Lite.
> the current ROM instruction set (can be changed; hexadecimal): `09, 15, 30, 23, 30, 2F, 30, F0`, which translates to:
```
LOAD 9
ADD 5
OUT
SUB 3
OUT
SUB 15
OUT
HALT
```

## requirements:
- [Go Configure Software Hub](https://www.renesas.com/en/software-tool/go-configure-software-hub)
- [Thonny](https://thonny.org/) (GUI, supports MicroPython)
- [mpremote](https://pypi.org/project/mpremote/) (CLI, install via `pip` in a venv)

## building:
- download `cpu_core.v`, `cpu_top.v`, `uart_tx.v`,
- open **Go Configure Software Hub**, choose an FPGA (SLG47910V (Rev BB) in my case).
- click the FPGA core, and in the file browser, add the above three files.
- move `cpu_top.v` to the top of the hierarchy, and press **Synthesize**.
- in the I/O planner, map as follows:  

| function           | core direction | port       |
| ------------------ | -------------- | ---------- |
| GPIO16_OUT [PIN 7] | Output         | led        |
| OSC_CLK            | Input          | clk        |
| OSC_EN             | Output         | clk_en     |
| GPIO4_OE [PIN 17]  | Output         | uart_tx_en |
| GPIO4_OUT [PIN 17] | Output         | uart_tx    |

- click **Generate Bitstream**.
- flashing: run `main.py` using `mpremote run src/main.py`; make sure the binary file within `main.py` corresponds to the bitstream you've added to the FPGA.
