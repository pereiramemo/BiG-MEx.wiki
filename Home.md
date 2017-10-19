Table of contents
=================

  * [Introduction](#introduction)
  * [Installation](#installation)
  * [Documentation](#documentation)
  * [Getting-started](#getting-started)


# Introduction

uf-BGCtoolbox is a suite of tools desgned for the mining of BGC domains and classes in unassembled metagenomic data. 
uf-BGC-toolbox consists of three modules: 
1) bgc_dom_annot: identification of BGC protein domains; 
2) bgc_dom_shannon: BGC domain-specific diversity estimation; 
3)  bgc_class_models: BGC class relative count (RC) predictions.

We used a machine learning approach to create the prediction models, which exploit conserved patterns in the domain architecture of BGC classes. Currently, uf-BGC-toolbox
includes 150 BGC domains and RC prediction models for 24 BGC classes designed for the analysis of marine metagenomic data.

# Installation

ufBGCtoolbox consists of four dokcer images: 
1. epereira/ufBGCtolbox:bgc_dom_annot 
2. epereira/ufBGCtolbox:bgc_dom_shannon 
3. epereira/ufBGCtolbox:bgc_dom_merged_shannon 
4. epereira/ufBGCtolbox:bgc_class_models

Before running ufBGCtoolbox it is necessary to install [docker](https://www.docker.com/).

Then just clone the github repository:
```
git clone git@github.com:pereiramemo/ufBGCtoolbox.git
```

All four images are in [dockerhub](https://hub.docker.com/). These will be downloaded automatically the first time you run the scripts.


# Documentation

### 1. bgc_dom_annot
This first module runs uproc using a BGC domain profile database. It takes as an input metagenomic unassembled data and outputs an abundance BGC domain profile table.

#### See help
```
sudo ./run_bgc_dom_annot.bash . . --help

Usage: bgc_dom_annot.bash <R1> <R2> <SR> <output directory> <options>
  
[-h|--help] [-i|--intpye CHAR] [-s|--sample CHAR] [-t|--nslots INT] [-v|--verbose]

-h, --help      print this help
-i, --intype    type of input data (i.e. prot or dna)
-s, --sample    sample name (default "metagenomeX")
-t, --nslots    number of slots (default 2)
-v, --verbose   run verbosely 

```

#### Example

```
sudo ./run_bgc_dom_annot.bash \
  sim_meta_oms-1_redu_r1.fasta.gz \
  sim_meta_oms-1_redu_r2.fasta.gz \
  out_dom_annot-1 \
  --intype dna \
  --nslots 2

```

####  Output
 out_dom_annot-1/class2domains2abund.tbl: colums are sample name, BGC class, domain, and domain abundance.
 out_dom_annot-1/counts.tbl: colums are sample name, domain, and domain abundance.

### 2. bgc_dom_shannon
bgc_dom_shannon has two different modes: sample and merge. The sample mode takes as an input metagenomic unassembled data and generates a targeted assembly of the domains. Subsequently, it clusters the assembled sequences and places these on pre-computed reference trees and computes the Shannon diversity index. The merge mode integrates the sample mode results and computes the diversity based on rarefied subsamples.


#### See help: sample mode
```
sudo ./run_bgc_dom_shannon.bash sample . . . --help

Usage: bgc_dom_shannon2.bash <input file> <R1> <R2> <SR> <output directory> <options>
  
[-h|--help] [-b|--blast t|f] [-c|--coverage t|f] [-d|--domains CHAR] 
[-f|--font_size NUM] [-id|--identity NUM] [-n|--num_iter NUM]
[-or|--only_rep t|f] [-p|--plot_tree t|f] [-ph|--plot_height NUM]
[-pw|--plot_width NUM] [-t|--nslots NUM] [-v|--verbose t|f]


-h, --help      print this help
-b, --blast     t or f, run blast against reference database
-c, --coverage  t or f, use coverage to compute diversity
-d, --domains   target domain names: comma separated list
-f, --font_size tree plot font size (R parameter, default 1)
-id, --identity clustering minimum identity (mmseqs2 parameter, default 0.7)
-n, --num_iter  number of iterations to estimate diversity distribution (default 100)
-or, --only_rep t or f, use only representative sequences in tree placement
-p, --plot_tree t or f, place sequences in reference tree and plot
-ph --plot_height       tree plot height (R parameter, default 12)
-pw --plot_width        tree plot width (R parameter, default 12)
-t, --nslots    number of slots (default 2)
-v, --verbose   t or f, run verbosely

```

####  Running example
```
sudo ./run_bgc_dom_shannon.bash sample \
  pe_bgc_dom1.gz \
  sim_meta_oms-1_redu_r1.fasta.gz \
  sim_meta_oms-1_redu_r2.fasta.gz \
  out_dom_div-1 \
  --blast t \
  --identity 0.5 \
  --plot_tree t \
  --only_rep t \
  --coverage t \
  --nslots 2 \
  --verbose t \
  --domains PKS_KS,Condensation
```
  
####  Output
For each domain we get the following files.

out_dom_annot-1/Condensation_cluster2abund.tsv: columnas are cluster name, sequence id and coverage.  
out_dom_annot-1/Condensation_div_est.pdf: diversity estimations violin plot.  
out_dom_annot-1/Condensation_div_est.tsv  
out_dom_annot-1/Condensation_subseqs.blout  
out_dom_annot-1/Condensation_subseqs.faa  
out_dom_annot-1/Condensation_tree_data/Condensation_placements_tree.pdf  
out_dom_annot-1/Condensation_tree_data/Condensation_query_info.csv  
out_dom_annot-1/Condensation_tree_data/Condensation_query.jplace  
out_dom_annot-1/Condensation_tree_data/Condensation_query.newick  
out_dom_annot-1/Condensation_tree_data/ref_added_query.align.fasta  


#### See help: merge mode
```
sudo ./run_bgc_dom_shannon.bash merge . . --help

Usage: merged_div_est.bash <input directory 1>,<input directory 2>,<input directory 3> <output directory> <options>

[-h|--help] [-d|--domain CHAR] [-fs|--font_size NUM] 
[-fts|--font_tree_size NUM] [-id|--identity NUM]  [-or|--only_rep t|f] 
[-pr|--plot_rare_curve t|f] [-pt|--plot_tree t|f] 
[-ph|--plot_height NUM] [-pw|--plot_width NUM] 
[-pth|--plot_tree_height NUM] [-ptw|--plot_tree_width NUM]
[-s|--sample_increment INT] [-v|--verbose t|f]


-h, --help      print this help
-d, --domain    domain name
-fs, --font_size        plot font size in rarefaction plot (R parameter, default 10)
-fts, --font_tree_size  plot font size in tree plot (R parameter, default 2)
-id, --identity clustering minimum identity (mmseqs2 parameter, default 0.7)
-n, --num_iter  number of iterations in each random subsampling
-or, --only_rep t or f, use only representative sequences in tree placement
-pr, --plot_rare_curve  t or f, make rare curve plot
-pt, --plot_tree        t or f, make tree plot
-ph, --plot_height      plot height (R parameter, default 4)
-pw, --plot_width       plot width (R parameter, default 8)
-pth, --plot_tree_height        plot height (R parameter, default 4)
-ptw, --plot_tree_width plot width (R parameter, default 8)
-s, --sample_increment  increment in rarefaction
-t, --nslots    number of slots (default 2)
-v, --verbose   t or f, run verbosely

```

####  Running example
```
sudo ./run_bgc_dom_shannon.bash merge \
  out_dom_div-1,out_dom_div-2,out_dom_div-3 \
  out_dom_merged_div_Condensation \
  --domain Condensation \
  --num_iter 50 \
  --sample_increment 20 \
  --plot_rare_curve t \
  --plot_tree t \
  --only_rep t \
  --nslots 2 \
  --verbose t
```

####  Output
out_dom_merged_div_Condensation/Condensation_cluster2abund.tsv  
out_dom_merged_div_Condensation/Condensation_model_div_est.pdf  
out_dom_merged_div_Condensation/Condensation_tree_data/Condensation_placements_tree.pdf  
out_dom_merged_div_Condensation/Condensation_tree_data/Condensation_query_info.csv  
out_dom_merged_div_Condensation/Condensation_tree_data/Condensation_query.jplace  
out_dom_merged_div_Condensation/Condensation_tree_data/Condensation_query.newick  
out_dom_merged_div_Condensation/Condensation_tree_data/Condensation/ref_added_query.align.fasta  

### 3. bgc_class_models
This module is based on the [bgcpred](https://git@github.com:pereiramemo/bgcpred.git) R package, which includes a library of BGC class abundance models. Based on the domain profile generated by bgc_dom_annot, this module computes the BGC class abundance profile.

#### See help
```
sudo ./run_bgc_class_models.bash . . --help

Usage: bgc_class_models.bash <input file> <output directory> <options>
  
[-h|--help] [-nc|--no-convert] [-v|--verbose]
 
-h, --help      print this help
-nc, --no-convert       do not convert to relative counts (default convert)
-v,--verbose    run verbosely

```

#### Running example
```
sudo ./run_bgc_class_models.bash \
  out_dom_annot-1/counts.tbl \
  out_class_models-1
```

####  Output
out_class_models-1/bgc_class_pred.pdf  
out_class_models-1/bgc_class_pred.tsv  

# Getting started


## 1. Gather data
In this example we will analize four different simulated metagenimc samples of the Ocean Sampling Day campaign 2014: OSD1, 2, 3 and 4.
First, we download the workable merged and un merged sequence data.


```
URL="https://owncloud.mpi-bremen.de/index.php/s/RDB4Jo0PAayg3qx/download?path=\
%2F2014%2Fdatasets%2Fworkable%2Fmetagenomes%2F"
BIN="$(readlink -m .)"
OUTPUT_DIR="$(readlink -m example/OSD_data/)"
SAMPLES=$( seq -s" " 1 4 )

for i in $( echo "${SAMPLES}" ); do  

 curl -o "${OUTPUT_DIR}/OSD${i}_ME_shotgun_workable_merged.fastq.gz" \
 "${URL}merged&files=OSD${i}_ME_shotgun_workable_merged.fastq.gz"

  curl -o "${OUTPUT_DIR}/OSD${i}_SE_shotgun_workable_merged.fastq.gz" \
  "${URL}merged&files=OSD${i}_SE_shotgun_workable_merged.fastq.gz"
  
  curl -o "${OUTPUT_DIR}/OSD${i}_R1_shotgun_workable.fastq.gz" \
  "${URL}non-merged&files=OSD${i}_R1_shotgun_workable.fastq.gz"  

  curl -o "${OUTPUT_DIR}/OSD${i}_R2_shotgun_workable.fastq.gz" \
  "${URL}non-merged&files=OSD${i}_R2_shotgun_workable.fastq.gz"
 
done

```

Once we have the data, we concatenate the SE and ME sequences.

```
for i in $( echo "${SAMPLES}" ); do

  cat "${OUTPUT_DIR}/OSD${i}_ME_shotgun_workable_merged.fastq.gz" \
  "${OUTPUT_DIR}/OSD${i}_SE_shotgun_workable_merged.fastq.gz" > \
  "${OUTPUT_DIR}/OSD${i}_ME_n_SE_shotgun_workable_merged.fastq.gz"

  rm "${OUTPUT_DIR}/OSD${i}_ME_shotgun_workable_merged.fastq.gz" \
  "${OUTPUT_DIR}/OSD${i}_SE_shotgun_workable_merged.fastq.gz"

done
```

## 2. run domanin annotation: bgc_dom_annot


```
for i in $( echo "${SAMPLES}" ); do

 sudo "${BIN}/run_bgc_dom_annot.bash" \
  "${OUTPUT_DIR}/OSD${i}_ME_n_SE_shotgun_workable_merged.fastq.gz" \
  "${OUTPUT_DIR}/out_dom_annot_osd${i}"-test \
  --intype dna \
  --nslots 4 \
  --sample "osd${i}" \
  --overwrite f \
  --verbose t

  echo "sample osd${i}"
  
done
```

## 3. run dviersity analysis: bgc_dom_div

Given that we are using Docker, all input files must be in the same directory.

```
for i in $( echo "${SAMPLES}" ); do

  sudo mv "${OUTPUT_DIR}/out_dom_annot_osd${i}"/se_bgc_dom.gz \
  "${OUTPUT_DIR}/se_bgc_dom_osd${i}".gz
  
done
  
```

Now we can run bgc_dom_div in sample mode.
```
for i in $( echo "${SAMPLES}" ); do

  sudo "${BIN}/run_bgc_dom_div.bash" sample \
  "${OUTPUT_DIR}/se_bgc_dom_osd${i}".gz \
  "${OUTPUT_DIR}/OSD${i}_R1_shotgun_workable.fastq.gz" \
  "${OUTPUT_DIR}/OSD${i}_R2_shotgun_workable.fastq.gz" \
  "${OUTPUT_DIR}/out_dom_div_osd${i}" \
  --blast t \
  --identity 0.5 \
  --plot_tree t \
  --only_rep t \
  --coverage t \
  --nslots 2 \
  --verbose t \
  --domains PKS_KS,PKS_AT
  
done
```


Estimated diversities:

Sample | PKS_KS | PKS_AT
---|---|---
OSD1 | 2.352 | 2.627
OSD2 | 1.908 | 2.102
OSD3 | 0.995 | 2.579
OSD4 | 0 | 2.049

To visualize the sequence placements the Condensation_placements_tree.pdf and PKS_KS_placements_tree.pdf images are generated:

Placed PKS_KS sequences from sample OSD1
![tree PKS_KS](https://github.com/pereiramemo/ufBGCtoolbox/blob/master/example/PKS_KS_placements_osd1.png)


Placed PKS_AT sequences from sample OSD1
![tree PKS_AT](https://github.com/pereiramemo/ufBGCtoolbox/blob/master/example/PKS_AT_placements_osd1.png)


Based on the "bgc_dom_div sample" ouput, we run "bgc_dom_div merge" for the PKS_KS domain first and then for PKS_AT.

```
sudo "${BIN}/run_bgc_dom_div.bash" merge \
"${OUTPUT_DIR}/out_dom_div_osd1","${OUTPUT_DIR}/out_dom_div_osd2",\
"${OUTPUT_DIR}/out_dom_div_osd3" \
"${OUTPUT_DIR}/out_dom_merged_div_osd_PKS_KS" \
--domain PKS_KS \
--num_iter 50 \
--sample_increment 20 \
--plot_rare_curve t \
--plot_tree t \
--only_rep t \
--nslots 2 \
--verbose t

sudo "${BIN}/run_bgc_dom_div.bash" merge \
"${OUTPUT_DIR}/out_dom_div_osd1","${OUTPUT_DIR}/out_dom_div_osd2",\
"${OUTPUT_DIR}/out_dom_div_osd3","${OUTPUT_DIR}/out_dom_div_osd4" \
"${OUTPUT_DIR}/out_dom_merged_div_osd_PKS_AT" \
--domain PKS_AT \
--num_iter 50 \
--sample_increment 20 \
--plot_rare_curve t \
--plot_tree t \
--only_rep t \
--nslots 2 \
--verbose t

```
This will output the rarefaction and tree plots to compare the domain diversity and composition between the three samples.

Placed PKS_AT sequences
![tree PKS_AT](https://github.com/pereiramemo/ufBGCtoolbox/blob/master/example/PKS_AT_placements_osd.png)


Rarefied PKS_AT diversity
![rare PKS_AT](https://github.com/pereiramemo/ufBGCtoolbox/blob/master/example/PKS_AT_rare_div_est_osd.png)


Diversity modelling PKS_AT
![tree PKS_AT](https://github.com/pereiramemo/ufBGCtoolbox/blob/master/example/PKS_AT_model_div_est_osd.png)



## 4. run the BCG class model predictions: bgc_model_class	

Note: The predictions are based on the bgc domain annotation
```
for i in $( echo "${SAMPLES}" ); do

sudo "${BIN}/run_bgc_class_models.bash" \
  "${OUTPUT_DIR}/out_dom_annot_osd${i}/counts.tbl" \
   "${OUTPUT_DIR}/out_class_pred_osd${i}" \
   --verbose t
   
done

```

Predicted abundances :

OSD1

![barplot1](https://github.com/pereiramemo/ufBGCtoolbox/blob/master/example/bgc_class_pred_osd1.png)

OSD2

![barplot2](https://github.com/pereiramemo/ufBGCtoolbox/blob/master/example/bgc_class_pred_osd2.png)

OSD3

![barplot3](https://github.com/pereiramemo/ufBGCtoolbox/blob/master/example/bgc_class_pred_osd3.png)

OSD4

![barplot4](https://github.com/pereiramemo/ufBGCtoolbox/blob/master/example/bgc_class_pred_osd4.png)
