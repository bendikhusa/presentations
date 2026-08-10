---
theme: academic
title: Pixel layer test system
author: Bendik Husa
date: August 10, 2026
katex: true
mermaid: true
---

# Pixel layer test system

Bendik Husa<br>
China-Norway ALICE International Symposium<br>
August 10, 2026

<img src="/fig/Uni_bergen_logo.svg" width="200">


---

# Assumptions

* You know what an FPGA is (kinda)
* Gateware = firmware
* If I say FoCal, I mean FoCal-E pixels

---
layout: two-cols
---

# FoCal-E pixel overview

* Two pixel layers consisting of 72 layer-modules
* Each module consists of 2 x 6 strings
* Each string has 12 or 15 ALPIDE chips
* 3,888 ALPIDE chips in total

::right::

<img src="/fig/focal.svg" width="400">

---
layout: two-cols
---

# ALPIDE

* Monolithic active pixel sensor (MAPS) chip developed by ALICE for use in the ITS2 detector
* Three operating modes: Inner Barrel, Outer Barrel Master and Outer Barrel Slave
* Controlled by CTRL lines and data sent out by serial transceivers
* Also used by the proton CT detector at University of Bergen

::right::

<img src="/fig/alpide.svg" width="900">

---
layout: two-cols
---

# ALPIDE testing

* How do we qualify ALPIDEs for our purpose?
* A document on ALPIDE classification has been released by ALICE ITS
* Only concerned with per-chip testing and yield
* This classification has partially been adapted in our own production
test
* Presents <span class="text-green-500">OK</span> / <span
class="text-red-500">NOK</span> scheme with tiered <span style="color:
#FFD700">gold</span> / <span style="color: #C0C0C0">silver</span> / <span
style="color: #CD7F32">bronze</span> subsets of <span class="text-green-500">OK</span>


::right::

<a
href="https://indico.cern.ch/event/930778/contributions/3912373/attachments/2063047/3461311/ALPIDE_series_mass_testing_and_classification-2.pdf">
<img src="/fig/test.svg" width="900">
</a>


---
layout: two-cols
---

# Production Test Box (PTB)
* Production Test Box (PTB) adapted from pCT project
* pCT uses ALPIDE chips in Inner Barrel mode only
* Implements the ALPIDE interface in gateware, and this is controlled by software on a PC via TCP/IP

::right::

<img src="/fig/ptbpcb.jpeg" width="700">

---
layout: two-cols
---

# Chip cable testing
* Chip cable testing happens on individual ALPIDE chips directly after bonding to chip cable
* Chip and chip cable is inserted into a clamshell socket for direct ALPIDE connections to FPGA SoC
* We don't want to test the chip as much as to test the connections on the chip cable


::right::

<img src="/fig/clamshell.jpeg" width="700">

---

# String testing
* String testing happens during and after assembly into strings
* Tests chips in final configuration
* No access to master-slave interface
* Connection to strings via transition card that converts ZIF connectors to FireFly connectors
<br>

<br>
<img src="/fig/TC.jpg">


---

# What does the pCT PTB test?

  | Test | Test method | Test mode |
  |------|-------------|------|
  | **Power test** | Measures voltage and current on the chip cable power rails and checks they are as expected | Chip cable |
  | **Chip ID** | Sweep chip IDs to check for stuck at faults here | Chip cable |
  | **Register** | Writes six test patterns to R/W registers on the ALPIDE | Both |
  | **High-speed link** | Reads the serial link and checks alignment and stability | Both |
  | **FIFO** | Writes four test patterns to all 32 ALPIDE RRU FIFOs and verifies readback | Both |

---

# What does the pCT PTB test?

  | Test | Test method | Test mode |
  |------|-------------|------|
  | **Analog scan** | Inject charge into ALPIDE pixels (built-in) | String |
  | **Digital scan** | Digital injection in pixel registers | String |
  | **Threshold scan** | Sweeps injection charge steps to create threshold S-curve | String |

---



# What's different about FoCal-E?
* Introduction of two operating modes in addition to Inner Barrel
* This means introduction of new tests, and new development to support new modes

So what changes?
1. Outer Barrel master uses 400 Mbps instead of 1.2 Gbps on the serial link
2. There is a separate Master-Slave interface that must be implemented from both perspectives 
3. Strings are now divided into several control regions

<div class="p-4 bg-blue-50 dark:bg-blue-950 border-l-4 border-blue-500 rounded-r shadow">
  <p class="font-bold text-blue-700 dark:text-blue-300">Note</p>
  <p class="text-sm">String testing is pretty much identical for FoCal-E because the Master-Slave interface is abstracted away</p>
</div>


---

# Some additional tests for FoCal-E

| Test | Test method | Test mode |
|------|-------------|-----------|
| Parallel data readout M | Test that a master can receive data on the 4-bit DDR bus | Chip cable |
| Parallel data readout S | Request data from the slave on the 4-bit DDR bus | Chip cable |
| Single-ended CTRL M| Test that the single ended CTRL can control a slave | Chip cable
| Single-ended CTRL S| Test control of chip by the single-ended CTRL | Chip cable |
| BUSY test M | Assert BUSY line and check master BUSY_ON | Chip cable |
| BUSY test S | Force busy with register write and check BUSY line | Chip cable |


---

# Development challenges
* The pCT system already works as it is, but not great. It can be unclear whether a fault is caused by the device or the
test itself. 
* Based on freeRTOS with lwip for networking which is hard to make changes to
* Want to move this to a more extensible platform like Linux
* Also needed to figure out how to load different gatewares at runtime
* PTB will be used during production in Wuhan, Helsinki and Kharkiv, so remote upgradability is essential

---


# Test system architecture
<img src="/fig/ptb.svg" width="1080">

---

# PTB server software written in Rust
* Motivation: in an embedded Linux system, especially when working with FPGA, a large number of issues stem from memory access issues
* These are very hard to debug
* The Linux system really has no way of knowing if a particular register exists in gateware
* Attempting to access a register that does not exist will result in a kernel panic
* Rust is very strict with memory management, which is perfect for a system like this
* How is this solved in Rust?

<img src="/fig/rust-logo-blk-invert.svg" width="200">


---

# Safe (and smooth) register accesses

<div class="grid grid-cols-2 gap-4">


```vhdl {all|1,6,7,22}
constant C_ADDR_IDLE :     t_offload_addr := 32X"3";
constant C_ADDR_NUM_WAIT : t_offload_addr := 32X"7";

-----

constant c_offload_ro_regs : t_offload_ro_regs := (
idle => '0',
pDTP_TX_status => (
idle => '0',
busy_stream => '0',
busy_data => '0',
complete => '0',
throttle_value => (others => '0')),
num_wait => (others => '0'));

-----

elsif unsigned(ipb_in.ipb_addr) = 
resize(unsigned(C_BASEADDR) 
+ unsigned(C_ADDR_IDLE), 32) then

reg_data_out(0) <= ipb_ro_regs.idle;
rd_ack <= '1';

```

````md magic-move
```rust 
pub static REGISTERS: &[Register] = &[
    Register {
        offset: OFFLOAD_BYTE_OFFSET + wtb(),
        name: "OFFLOAD.IDLE",
        access: ,
        mask: ,
        verify_write: false,
    },
];

let offset = 0x02;
let data = 0x07;
reg_write(offset, data);
```

```rust {3,5,6|12-14}
pub static REGISTERS: &[Register] = &[
    Register {
        offset: OFFLOAD_BYTE_OFFSET + wtb(3),
        name: "OFFLOAD.IDLE",
        access: RegisterAccess::ReadOnly,
        mask: 0x0000_0001,
        verify_write: false,
    },
];


let offset = 0x02;
let data = 0x07;
reg_write(offset, data);
```
```rust {14-22|15|16|17|18-21|23}
pub static REGISTERS: &[Register] = &[
    Register {
        offset: OFFLOAD_BYTE_OFFSET + wtb(3),
        name: "OFFLOAD.IDLE",
        access: RegisterAccess::ReadOnly,
        mask: 0x0000_0001,
        verify_write: false,
    },
];


let offset = 0x02;
let data = 0x07;
REGISTERS
    .iter()
    .find(|register| register.offset == offset)
    .ok_or_else(|| {
        Error::new(
            ErrorKind::InvalidInput,
            format!("register does not exist"),
        )
    })?;
reg_write(offset, data);
```

````



</div>

---

# Why is this important?
Argument: When the system is finished, you won't have any illegal register accesses<br>

<img src="/fig/sure.gif" width="200"/>

1. These registers are accessed via TCP by testing software and may be changed by anyone 
2. Some register accesses may be illegal but rare and/or not ever seen during development<br>
And:
3. Repeatedly encountering memory issues can slow development more than adding checks
4. Can cause unwanted behaviour or stability issues during testing and loss of test state


---

# alpidectl
* We made a lightweight cli tool that helps with basic lab access of chips
* Uses TCP over localhost to the existing server software

````md magic-move

```
ptb@ptb:~$ alpidectl discover
```

```
ptb@ptb:~$ alpidectl discover
MODE CONTROL REGION ID CHIP ID
IB                   2       0
IB                   2       1
IB                   2       2
IB                   3       3
IB                   3       4
IB                   3       5
OBM                  4      16
OBS                  4      17
OBS                  4      18
OBS                  4      19
OBS                  4      20
OBS                  4      22
OBM                  4      32
OBS                  4      33
OBS                  4      38
```


```
bendik@uib ~> alpidectl -n 192.168.1.10 discover
MODE CONTROL REGION ID CHIP ID
IB                   2       0
IB                   2       1
IB                   2       2
IB                   3       3
IB                   3       4
IB                   3       5
OBM                  4      16
OBS                  4      17
OBS                  4      18
OBS                  4      19
OBS                  4      20
OBS                  4      22
OBM                  4      32
OBS                  4      33
OBS                  4      38
```


````


--- 

# Some useful commands

Access register on specific ALPIDE
````md magic-move
``` 
ptb@ptb:~$ alpidectl --control-region 2 --chip-id 0 0x0001
0x01FC
```
```
ptb@ptb:~$ alpidectl --control-region 2 --chip-id 0 0x0001 0x01FD
```
````

Change IB/OB firmware
```
ptb@ptb:~$ alpidectl ib 
ptb@ptb:~$ alpidectl ob 
```

Enable on clock to ALPIDE
```
ptb@ptb:~$ alpidectl clock on
```

--- 

# Remote upgradability

In our Linux system, there are three things that we may need to upgrade after the PTB has been sent out to
producers:
1. FPGA bitstreams, stored on filesystem
2. The Linux filesystem itself, stored on storage drive
3. The bootloader, stored in separate flash memory

Thanks to RAUC, we get safe remote upgrades of the filesystem, and from the filesystem we can change the FPGA bitstreams which are just files<br>

Through the utility *flashcp*, we can write a new bootloader to the external flash device as well

This means that as long as we have a network connection, we can change everything running on the device from Bergen 

---

# Test operator code and GUI
* alpidectl is just a lab utility and will not be used for the actual testing
* Jie Yi has started rewriting the Python code from pCT
* Will be a brand new software in Python, but perform the same job
* Main goal is to reduce boilerplate code and have an easy and modular way of adding new tests
* Uses same TCP interface as the old pCT solution (and alpidectl)

---


# Current status

* Able to do some tests on strings for IB, Jie will talk about this
* Full Linux system implemented and mostly working host code
* Currently working on the gateware changes needed for the chip cable tests
* Also troubleshooting a network issue
* The goal is to be finished very soon, ideally before september

---

