## Introduction
uf-BGCtoolbox is a suite of tools desgned for the mining of BGC domains and classes in unassembled metagenomic data. 
uf-BGC-toolbox consists of three modules: 
1) bgc_dom_annot: identification of BGC protein domains; 
2) bgc_dom_shannon: BGC domain-specific diversity estimation; 
3)  bgc_class_models: BGC class relative count (RC) predictions.

We used a machine learning approach to create the prediction models, which exploit conserved patterns in the domain architecture of BGC classes. Currently, uf-BGC-toolbox
includes 150 BGC domains and RC prediction models for 24 BGC classes designed for the analysis of marine metagenomic data.


## Documentation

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

#### Example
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

#### Example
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

#### Example
```
sudo ./run_bgc_class_models.bash \
  out_dom_annot-1/counts.tbl \
  out_class_models-1
```