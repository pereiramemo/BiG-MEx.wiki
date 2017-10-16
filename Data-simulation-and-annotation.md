Table of contents
=================

  1. [Introduction](#introduction)
  2. [Requirements](#requirements)
  3. [Downloading-complete-genomes](#Downloading-complete-genomes)
  4. [BGC-class-annotation](#BGC-class-annotation)
  5. [Metagenome-simualtion](#Metagenome-simualtion)
  6. [BGC-domain-annotation](#BGC-domain-annotation)


## 1. Introduction
In this workflow we will generate the BGC class and domain abundance tables
used to generate the BGC class relative counts (RCs) models used in
(Pereira-Flores et al., 2018). These models are based on the Complete genome
sequences of the Ocean Microbial Reference Gene Catalogue (OM-RGC) (Sunagawa et
al., 2015) and the Metagenome Assembled Genomes of TARA Oceans (MAGs) (Delmont,
et al., 2017).


## 2. Requirements
These tools will be used:

[SAMtools](http://samtools.sourceforge.net/)
[BBMap](https://sourceforge.net/projects/bbmap/)
[PEAR](https://sco.h-its.org/exelixis/web/software/pear/)
[EMBOSS](http://emboss.sourceforge.net/)
[MetaSim](https://ab.inf.uni-tuebingen.de/software/metasim)
[antiSMASH](http://docs.antismash.secondarymetabolites.org/)
[UProC](http://uproc.gobics.de/)
[FragGeneScan](https://sourceforge.net/projects/fraggenescan/)
[Bedtools](http://bedtools.readthedocs.io/en/latest/)

## 3. Downloading-complete-genomes
We will follow an approach similar to
[link](https://www.ncbi.nlm.nih.gov/genome/doc/ftpfaq/#allcomplete)

First we download the [OM-RGC taxonomy table](files/OM_reference_genomes_proka.csv) and the
[assembly_summary.txt](ftp://ftp.ncbi.nlm.nih.gov/genomes/refseq/bacteria/assembly_summary.txt) table form NCBI.










