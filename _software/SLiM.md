---
layout: software-page
title: SLiM
name: SLiM
gh_org: MesserLab
homepage: https://messerlab.org/slim/
docs_url: http://benhaller.com/slim/SLiM_Manual.pdf
publication: https://doi.org/10.1093/molbev/msy228
logo: https://raw.githubusercontent.com/MesserLab/SLiM/refs/heads/master/QtSLiM/icons/AppIcon64.svg
priority: 10
force_show_title: true
category: simulate
code_snippet: |2
  initialize() {
      initializeTreeSeq();
      initializeMutationRate(1e-8);
      initializeMutationType(
          "m1", 0.5, "e", 0.001
      );
      initializeGenomicElementType(
          "g1", m1, 1.0
      );
      initializeGenomicElement(
          g1, 0, 999999
      );
      initializeRecombinationRate(1e-8);
  }
  1 early() { sim.addSubpop("p1", 500); }
  2000 late() { 
      sim.treeSeqOutput("out.trees");
  }
---
SLiM is a forward-time population genetics simulator capable of simulating arbitrarily
complex evolutionary scenarios, which can output a tree sequence file at the end of simulation. The underlying individual-based simulation
engine is highly optimized to enable modeling of entire chromosomes in
large populations. There is also a graphical user interface
for easy simulation set-up, interactive runtime control, and dynamical
visualization of simulation output.
