---
theme: academic
title: Wishbone architecture
author: Bendik Husa
date: December 16, 2026
katex: true
mermaid: true
layout: cover
image: /fig/wishbone.jpg
backgroundSize: contain
---

# Thoughts on bus architecture

Bendik Husa<br>
December 16, 2026

<img
  src="/fig/thinker.png"
  alt="The Thinker"
  class="absolute bottom-10 right-10 w-60 rounded"
/>

---
layout: image-right
image: /fig/commarch.svg
backgroundSize: contain
---

# Introduction

- On the readout board, we need a way to talk to each component in the design
- We have many protocols going in, and each are going to either aux or main FPGA
- We will need a bus system to interconnect all the subparts
- Need a strategy to tie aux to main through such a system
- Looked into how it was done in ITS2 and read the RU schematics

---
layout: center
---

# Readout unit schematics

<script setup>
import schematicUrl from './fig/sch.svg?url'
</script>

<a :href="schematicUrl" target="_blank" rel="noopener">
  <img
    :src="schematicUrl"
    alt="FoCal Pixel Readout Unit block diagram"
    class="mx-auto block max-h-[420px] max-w-full rounded border border-[#d3c7b2]"
  />
</a>

--- 

# Wishbone compared to other buses 

- Have we considered other buses?
- Could also use Avalon-MM or AXI4
- I looked into if this has any benefit
- Since wishbone also supports burst mode and pipelined transfer I don't see any benefit
- We probably will not use any Xilinx IP with an AXI4 interface either

<br>

<div class="slide-tables">

| Bus | Register access | Benefit |
| --- | --- | --- |
| Wishbone B4 | Pipelined, burst | Matches the ITS2 bus |
| AXI4 | Pipelined, burst | Fits AMD/Xilinx IP |
| AXI4-Lite | Classic single transfer | Fits AMD/Xilinx IP |
| Avalon-MM | Pipelined, burst | None really without using Altera |

</div>

---
layout: image
image: /fig/wbarch.svg
backgroundSize: contain
---


---

# PeakRDL

- We will be using peakRDL to generate our registers
- Provides a single source of truth in the form of SystemRDL (Register Definition Language)
- The tool installed as a Python package and included in the pixel repo already when you run scripts/env.sh
- Provides plugins for various tasks

```bash
(.venv) bendik@uib ~/r/pixelru_mainfpga (feature/wishbone-if)> peakrdl --plugins
importers:
        ip-xact --> peakrdl-ipxact 3.5.0
exporters:
        ip-xact --> peakrdl-ipxact 3.5.0
        html --> peakrdl-html 2.12.2
        c-header --> peakrdl-cheader 1.1.0
        systemrdl --> peakrdl-systemrdl 1.0.1
        uvm --> peakrdl-uvm 2.4.0
        regblock --> peakrdl-regblock 1.3.1
```

---

# Using PeakRDL

- Steps to use:
1. Define registers in .rdl files
2. Run peakrdl on the file and specify the format and output

```bash
peakrdl regblock src/modules/counter/counter.rdl \
  --cpuif wishbone --module-name counter_wb_regs --hwif-report \
  -o src/modules/counter/rtl/wb_regs
```

- Should not be checked in to git but be part of a build script. Only .rdl will be a part of the repo and all code is generated
locally

---
layout: two-cols-header
---

# Register definition

::left::

```systemrdl
addrmap counter {
    reg {
        name = "Counter control register";
        field {
            name = "Enable counter";
            sw = rw;
            hw = r;
        } enable[1] = 0;
        field {
            name = "Reset counter";
            sw = rw;
            hw = r;
        } reset[1] = 0;
    } ctrl;
    reg {
        name = "Count value register";
        field {
            name = "32-bit count value";
            sw = r;
            hw = w;
        } count[32] = 0;

    } count;
};
```

::right::

<div class="slide-tables">

## counter address map

Absolute Address: `0x0` · Base Offset: `0x0` · Size: `0x8`

|Offset|Identifier|          Name          |
|------|----------|------------------------|
|  0x0 |   ctrl   |Counter control register|
|  0x4 |   count  |  Count value register  |

### ctrl register

Absolute Address: `0x0` · Base Offset: `0x0` · Size: `0x4`

|Bits|Identifier|Access|Reset|     Name     |
|----|----------|------|-----|--------------|
|  0 |  enable  |  rw  | 0x0 |Enable counter|
|  1 |   reset  |  rw  | 0x0 | Reset counter|

### count register

Absolute Address: `0x4` · Base Offset: `0x4` · Size: `0x4`

|Bits|Identifier|Access|Reset|       Name       |
|----|----------|------|-----|------------------|
|31:0|   count  |   r  | 0x0 |32-bit count value|

</div>


---
layout: two-cols-header
---

# Register definition

::left::

```systemrdl
addrmap counter {
    reg {
        name = "Counter control register";
        field {
            name = "Enable counter";
            sw = rw;
            hw = r;
        } enable[1] = 0;
        field {
            name = "Reset counter";
            sw = rw;
            hw = r;
        } reset[1] = 0;
    } ctrl;
    reg {
        name = "Count value register";
        field {
            name = "32-bit count value";
            sw = r;
            hw = w;
        } count[32] = 0;

    } count;
};
```

::right::

```c
// reg - counter::ctrl
#define COUNTER__CTRL__ENABLE_bm 0x1
#define COUNTER__CTRL__ENABLE_bp 0
#define COUNTER__CTRL__ENABLE_bw 1
#define COUNTER__CTRL__ENABLE_reset 0x0
#define COUNTER__CTRL__RESET_bm 0x2
#define COUNTER__CTRL__RESET_bp 1
#define COUNTER__CTRL__RESET_bw 1
#define COUNTER__CTRL__RESET_reset 0x0

// reg - counter::count
#define COUNTER__COUNT__COUNT_bm 0xffffffff
#define COUNTER__COUNT__COUNT_bp 0
#define COUNTER__COUNT__COUNT_bw 32
#define COUNTER__COUNT__COUNT_reset 0x0

// addrmap - counter
typedef struct __attribute__ ((__packed__)) {
    uint32_t ctrl;
    uint32_t count;
} counter_t;
```

--- 

# Ease of use

- I wanted to use SystemVerilog interfaces to make this easy to use for each module
- When used like this, all you need to do is to add a slave interface to your module:

```system-verilog
module counter (
    input  logic        clk,
    input  logic        rst,
    output logic [31:0] count,

    wishbone_intf.agent wb
);
```

- In addition to this, you have to provide a .rdl file with your register definitions
- Luckily, regblock with --cpuif=wishbone provides exactly such an interface
- Generates a wishbone block with registers that you can just forward this interface to in your design


