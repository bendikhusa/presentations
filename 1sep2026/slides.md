---
theme: academic
title: Pixel update
author: Bendik Husa
date: September 1, 2026
katex: true
mermaid: true
---

# Pixel update

Bendik Husa<br>
FoCal Lunch Meeting<br>
September 1, 2026

<img src="/fig/Uni_bergen_logo.svg" width="200">


---
layout: two-cols
---

# Production Test Box (PTB)
* Adapted from proton CT project at UiB
* Will be used to produce detector layers in Wuhan, Helsinki and Kharkiv
* Currently under development
* Allows testing ALPIDE chip cables individually or partial/fully assembled strings
* I am working on the PTB board and Jie Yi from CCNU is working on the Python software
* Just strengthened our team by hiring Christian Vatnøy for 3-6 months to work on the Python software as well


::right::
<img 
    src="/fig/ptbplain.png" width="200" style="filter: brightness(1.25);"
/>

<div class="grid grid-cols-2 gap-4 items-center">
  <img src="/fig/ptbyama.png" class="w-full" style="filter: brightness(1.25);"
/>
  <img src="/fig/frame.png" class="w-full" style="filter: brightness(0.7);"
/>
</div>
<br>
<img 
    src="/fig/string.png" width="700" style="filter: brightness(1.25);"
/>


---
layout: two-cols-header
---

# Work that has been done

* Ported the entire system from a real-time operating system to Linux
* Rewrote code to implement all functionality for inner barrel mode
* Implemented full remote upgradability of the entire system (linux, firmware, bootloader etc.)
* Implemented live hotswap of FPGA bitstreams
* Register access and FIFO test working for IB, OBM and OBS on strings


::left::

<img 
    src="/fig/ptb.svg" width="600"
/>

::right::

<br>
  

```
 ptb@ptb:~$ alpidectl discover
 MODE CONTROL REGION ID CHIP ID as well as development
 IB                   2       0
 IB                   3       5
 OBM                  4      16
 OBS                  4      17
```



---
layout: two-cols
---

# Work in progress
* Outer Barrel master mode is implemented for strings, but high-speed link is not working correctly
* Outer Barrel slave mode is partially implemented on string, but pending software work
* Also need to implement master/slave interface from both sides for outer barrel chip cable

::right::

<img 
    src="/fig/alpide.svg" width="450"
/>



---
layout: two-cols
---

# Status and timeline

<style scoped>
table {
  font-size: 0.75rem;
}

th,
td {
  padding: 0.25rem 0.5rem;
}

.yes {
  color: #22c55e;
  font-weight: 600;
}

.no {
  color: #ef4444;
  font-weight: 600;
}

.in-progress {
  color: #eab308;
  font-weight: 600;
}

.not-started {
  color: #9ca3af;
  font-weight: 600;
}
</style>

| Function | pcT PTB | FoCal PTB |
|---|---|---|
| Operating system | FreeRTOS | Linux |
| Remote upgradability | <span class="no">no</span> | <span class="yes">yes</span> |
| Multiple firmwares | <span class="no">no</span> | <span class="yes">yes</span> |
| Error handling | <span class="no">no</span> | <span class="yes">yes</span> |
| Inner barrel string | <span class="yes">yes</span> | <span class="yes">yes</span> |
| Inner barrel chip | <span class="yes">yes*</span> | <span class="yes">yes</span> |
| OB master string | <span class="no">no</span> | <span class="in-progress">in progress</span> |
| OB master chip | <span class="no">no</span> | <span class="in-progress">in progress</span> |
| OB slave string | <span class="no">no</span> | <span class="in-progress">in progress</span> |
| OB slave chip | <span class="no">no</span> | <span class="not-started">not started</span> |


::right::


* Production tests should have been ready by the end of August but is not
* Very high priority for development
* Really hard to estimate time on OB master high-speed link because this is debugging
* OB slave follows from this because it uses the same high-speed link
* OB master/slave interface should be 1-2 weeks of work if everything goes smoothly
* We have also spent a significant amount of time debugging hardware
* We will send an inner barrel PTB to Kharkiv soon and we can add functionality remotely

---

# Python software from Jie
* Inner Barrel string mode is implemented
* He can do all the tests defined for the pCT PTB like analog scan and digital scan
* I think he can do outer barrel on string as well but I need to get the FPGA design working 
* Working on chip cable mode but this should be identical to string
* Jie is remote but now we have Christian in-house to help with actual integration as well as development

---
layout: two-cols
---

# Main FPGA
* Development of the main readout design is going forward but not convincingly
* Focus is a bit unclear and we are not really working as a cohesive team
* We have a team of five, but we are all distracted with other things
* We will be trying to improve the structure of this effort
* I hope to wrap up PTB soon to help

::right::

| Person | Current task | 
| ------ | ------------ |
| Bendik | PTB          |
| Attiq  | RU control   |
| Shoulong | RU Datapath |
| Finn   | ALPIDE control |
| Madalin | Beam testing (HW) | 


---

# Auxiliary FPGA
* The auxiliary FPGA design is inherited from the ITS2 readout
* Moved to a new FPGA
* We will improve the scrubbing to not rewrite the FPGA continuously and add new communication links
* Finishing this design is primarily a task for me when I get the time
* Master students William and Sigrid made great progress on this the last year
* We currently have no master students to work on this and the only recent progress was made by Johan who built the
project with the new pinout to verify for Tivadar


