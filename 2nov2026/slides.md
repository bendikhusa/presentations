---
theme: academic
title: Production Test Box update
author: Bendik Husa
date: November 2, 2026
katex: true
mermaid: true
---

# Production Test Box update

Bendik Husa<br>
November 2, 2026

<img src="/fig/Uni_bergen_logo.svg" width="200">


--- 

# Reminder
* I am working on both the FPGA firmware and the server side Rust software, Christian working on server side, as well as
Python and GUI
* We are trying to make sense of the old tests and to implement OBM/OBS mode on strings
* After this: OBM/OBS in yamaichi
* Ola's implementation of the transceiver in firmware only works down to 800 Mbps
* Had to reimplement this solution in a different way
* "It should work but it doesn't"
* Christian working on implementing analog scan last week


--- 
layout: two-cols
---

# Firmware design

* Had issues figuring out why the serial transceiver was not working for OB
* I probed the signal and could not really see a signal at all
* Tried using the OB firmware on an IB chip configured to run at 400 Mbps
* This works, and is even accepted in the PTB software and we can read out the chip
* Something must be wrong with the setup of the ALPIDE 
* The reason: IB speed MUST be set to 1.2 Gbps for OBM at 400 Mbps to work

::right::

<img 
    src="/fig/ibspeed.png" width="450"
/>
From the ALPIDE manual

---
layout: two-cols
---

# OBM readout
* So now it works, but this is just the link
* We are working on a robust solution to read this out in the Rust software
* In principle this means that there is no reason why this shouldn't work from Jie's software because he has complete
control of registers
* However, we are looking into if we can make this "abstracted away" by ptb-server somehow. 
* We are able to read out data but it is not a "nice" solution yet, so don't think this work is complete. Christian is
looking at this now.


::right::


<img 
    src="/fig/ibstring_plot.svg" width="450"
/>

---
layout: two-cols
---

# OBM readout
* So now it works, but this is just the link
* We are working on a robust solution to read this out in the Rust software
* In principle this means that there is no reason why this shouldn't work from Jie's software because he has complete
control of registers
* However, we are looking into if we can make this "abstracted away" by ptb-server somehow. 
* We are able to read out data but it is not a "nice" solution yet, so don't think this work is complete. Christian is
looking at this now.


::right::


<img 
    src="/fig/obstring_plot.svg" width="450"
/>


---
layout: two-cols
---

# Digital scan and threshold scan
* I said in the last meeting that implementing these is trivial
* So I did, it was actually quite easy because of how Christian set up his analog_scan function 
* These are now supported as native scans, but still a bit rough 


---
layout: two-cols
---


<img 
    src="/fig/threshold_chip0.svg" width="450"
/>

<img 
    src="/fig/threshold_chip1.svg" width="450"
/>

::right::


<img 
    src="/fig/scurve_chip0.svg" width="400"
/>

<img 
    src="/fig/scurve_chip1.svg" width="400"
/>

--- 

# Remaining work
* Clean up and finalize the OBM/OBS on string
* Implement firmware for OBM/OBS on string
* Implement the OBM/OBS specific tests (Christian?)
* Noisy pixel test (Christian?)
* Integrate all of this with Jie's software and general GUI work
