---
theme: academic
title: ALICE Forward Calorimeter (FoCal)
author: Bendik Husa
date: November 10, 2026
katex: true
mermaid: true
layout: image-right
image: /focal2.png
backgroundSize: contain
---

# ALICE Forward Calorimeter (FoCal)

Bendik Husa<br>
November 10, 2026

<div
  class="absolute bottom-8 left-10 flex items-center gap-6 rounded-xl px-5 py-3 shadow-sm"
  style="background-color: #333333;"
>
  <img src="/fig/focallogo.svg" class="h-14 w-auto" />
  <img src="/fig/alicelogo.png" class="h-14 w-auto" />
</div>

---
layout: two-cols
---


<GlbModel src="fig/step/focalmounted.glb" :exposure="0.4" auto-rotate/>

::right::

# FoCal

* New subdetector in ALICE at the LHC, slated for data taking in Run 4 (2030)
* Designed as a sampling calorimeter, but with extra shower tracking enabled by ALPIDE
* It's really three separate detectors squeezed into one with unclear naming:
1. FoCal-H
2. FoCal-E
3. FoCal-E Pixels
* An international effort, with institutions all over the world contributing to research and development
* I do FPGA design for ALPIDE readout in pixels

---
layout: image-right
backgroundSize: contain
image: /fig/alice.png
---

# Where is it and why do we need it?

* According to the plan it will be installed in the summer of 2028 and be commissioned for data-taking in Run 4 in 2030. 
* It will add calorimetry to the Forward Region, enabling some new physics
* Where is it?

---
layout: image-right
backgroundSize: contain
image: /fig/focalinalice.png
---

# Where is it and why do we need it?

* According to the plan it will be installed in the summer of 2028 and be commissioned for data-taking in Run 4 in 2030. 
* It will add calorimetry to the Forward Region, enabling some new physics
* It's here, about 7 meters from the interaction point

---
layout: image-left
backgroundSize: contain
image: /fig/pseudo.svg
---

# FoCal

* Detector is in the forward region ($3.2 < \eta < 5.8$)

---
layout: image-left
backgroundSize: contain
image: /fig/focalpseudo.svg
---

# FoCal

* Detector is in the forward region ($3.2 < \eta < 5.8$)
* Which means it will be active in this region

---
layout: image-left
backgroundSize: contain
image: /fig/focalpseudofull.svg
---

# FoCal

* Detector is in the forward region ($3.2 < \eta < 5.8$)
* Which means it will be active in this region
* For reference, here are some of the other detectors in ALICE
* With the exception of FIT (not shown), none are in the same region

---

# Pseudorapidity of FoCal

<BeamCone />

---

# Physics goals
* Detector is part of studying gluon saturation and low-x physics
* Will be used to study:
1. Prompt and isolated photons ($\gamma$) (very important for gluon saturation)
2. Identified $\pi^0$ and other neutral mesons
3. $J/\psi$ and its excited states
4. W and Z bosons, inclusive jets
5. Correlations between: di-hadron, di-jet, $\gamma$+hadron, $\gamma$+jet


---
layout: image-left
image: /fig/focal2.png
backgroundSize: contain
---

# Geometry

* Detector consists of three subdetectors wrapped around the beam pipe

---
layout: image-left
image: /fig/beampipe.png
backgroundSize: contain
---

# Geometry

* Detector consists of three subdetectors wrapped around the beam pipe
* Segmented in the middle to allow assembly and disassembly without disturbing the beam pipe

---
layout: image-left
image: /fig/focalh.png
backgroundSize: contain
---

# Geometry

* Detector consists of three subdetectors wrapped around the beam pipe
* Segmented in the middle to allow assembly and disassembly without disturbing the beam pipe
* This large chunk of copper in the back is FoCal-H


---
layout: image-left
image: /fig/focal-e.png
backgroundSize: contain
---

# Geometry
* Detector consists of three subdetectors wrapped around the beam pipe
* Segmented in the middle to allow assembly and disassembly without disturbing the beam pipe
* This large chunk of copper in the back is FoCal-H
* And this is FoCal-E, consisting of 22 equal modules
* In each module, there are 18 FoCal-E layers and 2 FoCal-E pixel layers

---
layout: image-left
image: /fig/focal-e-pixels.png
backgroundSize: contain
---

# Geometry

* These are the pixel layers, with 6 strings of 15 ALPIDEs each
* A total of 3,888 ALPIDEs in FoCal-E
* Special mention because Dieter Röhrich and the University of Bergen is leading the development of this part of FoCal

---
layout: image-left
image: /fig/coppertubes.png
backgroundSize: contain
---

# FoCal-H (hadronic)

* FoCal-H conceived as a grid of copper tubes with scintillation fibers inside 
* Stackable design, with 5 layers of copper tubes epoxied together known as a raft
* Will have 89 rafts, each made up of 1000 copper tubes, so 89000 tubes
* Each copper tube has only one scintillation fiber, but these are bundled for readout
* This is a lot of copper, and the whole detector will weigh about 7 tons
---
layout: image-left
image: /fig/newhcal.png
backgroundSize: contain
---

# FoCal-H (hadronic)
* Difficult to produce, so now moving to grooved copper plates
* The copper acts as an absorber for incident hadrons to interact with and generate showers to excite the
scintillation fibers inside
* To absorb as much as possible of the energy, we want it to be at least 5 interaction lengths. 
* For this copper with voids, one interaction length is about $\lambda_{\text{int}} = 20\,\text{cm}$
* The length of the copper plates have been selected to be 110 cm


---
layout: two-cols
---
# FoCal-H readout principle
* Several fibers (~tens) are combined into what are called bundles
* Each bundle is around $1\,\text{cm}^2$ and secured to a collecting plate

::right::

<div class="absolute right-10 top-1/2 -translate-y-1/2 flex flex-col items-center gap-4">
  <img src="/fig/bundling.jpg" style="width: auto; height: 250px;" />
  <img src="/fig/sipmpanel.jpg" style="width: auto; height: 265px;" />
</div>

---
layout: two-cols
---
# FoCal-H readout principle
* Several fibers (~tens) are combined into what are called bundles
* Each bundle is around $1\,\text{cm}^2$ and secured to a collecting plate
* A silicon photomultiplier is mounted on the ends of each bundle
* Read out by a board they bought from CMS (H2GCROC) and connected directly to a board they bought from CERN (lpGBT)
* Still not easy, lots of work doing testing, calibration and integration

::right::

<div class="absolute right-10 top-1/2 -translate-y-1/2 flex flex-col items-center gap-4">
  <img src="/fig/sipmpanel.jpg" style="width: auto; height: 265px;" />
  <img src="/fig/hcalsipm.png" style="width: auto; height: 215px;" />
</div>

---
layout: image-left
image: /fig/designconcept.svg
backgroundSize: contain
---

# FoCal-E (electromagnetic)
* 20 layers, 18 are pads and 2 are pixels
* As mentioned in lectures, we want to have around $20\,X_0$ to fully absorb a shower
* For each layer, Tungsten is used as absorber material, similar to copper in FoCal-H
* Since Tungsten has $X_0 = 0.35\,\text{cm}$, each Tungsten layer is 0.35 cm thick
* In total, we get $20\,X_0$ for the electromagnetic calorimeter

---
layout: image-right
image: /fig/pads.png
backgroundSize: contain
---

# Low granularity layers
* Made using an 8x8 grid of 1 x 1 cm p-type silicon detector
* Electromagnetic radiation interacts with the Tungsten and creates showers
* The Molière radius of Tungsten is 0.9 cm. Coincidence that this is comparable to the area of a pad?
* Silicon detectors are read out directly by HCGROC, similar to FoCal-H

---
layout: image-right
image: /fig/padPCB_bonding3.png
backgroundSize: contain
---

# Low granularity layers
* Made using an 8x8 grid of 1 x 1 cm p-type silicon detector
* Electromagnetic radiation interacts with the Tungsten and creates showers
* The Molière radius of Tungsten is 0.9 cm. Coincidence that this is comparable to the area of a pad?
* Silicon detectors are read out directly by HCGROC, similar to FoCal-H

---
layout: image-right
image: /fig/alpidepixels.svg
backgroundSize: contain
---

# High granularity layers

* Made with ALPIDEs
* 512 x 1024 pixels that can be either 1 or 0

---
layout: image-right
image: /fig/alpidepixelszoom.svg
backgroundSize: contain
---

# High granularity layers

* Made with ALPIDEs
* 512 x 1024 pixels that can be either 1 or 0
* A lot of pixels, hard to see
* Needed because we want to separate photons with down to 1 mm separation, impossible with 1 $\text{cm}^2$ low
granularity pads
* A pixel is 27 µm x 29 µm, which is way more granularity than we need


---
layout: image-right
image: /fig/alpidehgcells.svg
backgroundSize: contain
---

# High granularity layers
* We can use the extra granularity for something
* Here we have grouped 32 x 32 pixels into something called an HG cell
* The number of pixels in this HG cell is roughly proportional to the energy of the shower

---
layout: image-right
image: /fig/hghit2.svg
backgroundSize: contain
---

# High granularity layers
* We can use the extra granularity for something
* Here we have grouped 32 x 32 pixels into something called an HG cell
* The number of pixels in this HG cell is roughly proportional to the energy of the shower
* Simplying counting these pixels give a sort of analog value
* Known as digital calorimetry and forms the basis for the Bergen pCT detector

---

# Pixel assembly

<GlbModel src="fig/step/string.glb" :exposure="0.65"/>

---

# Questions

<v-clicks>

- Q: Does the ALPIDE pixel size mean that you can separate two photons that are 30 µm apart?
- A: In principle two photons could make two pixels fire, but we would not know if there was one or two. Also, without
Tungsten, most photons would pass through the silicon
- Q: Could we replace all the pad layers with ALPIDEs and rely on the quasi-analog pixels?
- A: Yes, this is done in the proton CT project as well as the EPICAL-2 prototype preceding FoCal
- Follow-up Q: Why did FoCal go for pads in spite of this?
- A: Probably cost, but also because the ALPIDE is very slow, with integration time of 5 µs. Pads can measure per bunch-crossing (25 ns)
- Q: Why Tungsten instead of a thicker silicon detector?
- A: The radiation length of Tungsten is 0.35 cm and the Molière radius is 0.89 cm, while for Silicon it is 9.37 cm and 4.94 cm respectively. This means more contained showers and a smaller detector. 
two photons could make two pixels fire, but we would not know if there was one or two. Also, without Tungsten, most
photons would pass through the silicon
</v-clicks>

