# Getting started
## 0. Installing BiG-MEx
In case you haven't installed BiG-MEx yet, we show the commands to install it (i.e., clone the repository (using GNU/Linux)). First, we will create a folder where we will run the tutorial:

```bash
mkdir bigmex_tutorial/
cd bigmex_tutorial
```

Once we moved into the newly created folder we can clone the repository. This will download the necessary scripts to run the tool. 
In this example we will be using the scripts based on docker. 

```bash
wget https://raw.githubusercontent.com/pereiramemo/BiG-MEx/master/docker_run_scripts/run_bgc_profiler.bash
wget https://raw.githubusercontent.com/pereiramemo/BiG-MEx/master/docker_run_scripts/run_bgc_dom_div.bash
```

Next, we make the scripts executable.

```bash
chmod +x run_bgc_profiler.bash
chmod +x run_bgc_dom_div.bash
```

## 1. Gathering the data
In this example, we will run BiG-MEx to analyze three different metagenomic samples of the [Ocean Sampling Day campaign 2014](https://www.microb3.eu/osd.html): OSD2, 3 and 4.

First, we are going to download the (already preprocessed) metagenomic merged and unmerged sequence data.

```bash
URL=""
BIN="$(pwd)"
WORKDIR="$(pwd)/workdir"

mkdir "${WORKDIR}"
cd "${WORKDIR}"
curl -o metagenomic_samples.tar.gz "${URL}"
tar xzfv metagenomic_samples.tar.gz 
```

## 2. Annotating the BGC domains, and generating the domain counts and class abundance profiles
BiG-MEx uses [UProC](http://uproc.gobics.de/) 1.2.0 software (Meinicke, 2014) to classify short-read sequences into BGC domains. For this task, UProC has been trained with manually curated amino acid sequences of 150 antiSMASH hidden Markov model profiles (HMMs) (Weber et al., 2015).  
From the BGC domain annotation, first, we create the domain counts profile, which is then used as an input to estimate the BGC class abundance profile using [bgcpred](https://github.com/pereiramemo/bgcpred) R package. In this example, we will use the Marine BGC class abundance models to estimate the abundance profile.

For more accurate analyses, we recommend predicting the Open Reading Frames (ORFs) on the short-read sequences and annotating the BGC domains on the predicted ORF amino acid sequences. You could use [FragGeneScanPlusPLus](https://github.com/unipept/FragGeneScanPlusPlus) for this task, which is very accurate and fast. However, for this tutorial, we included the predicted ORFs (i.e., OSD*_orfs.faa) in metagenomic_samples.tar.gz.

The module of BiG-MEx in charge of the mentioned tasks is **bgc_profiler**. The previously downloaded script **run_bgc_profiler.bash** is a convenient wrapper to call this module through the docker image.  

```bash
OUTPUT_DIR="${WORKDIR}/metagenomic_samples"
NSLOTS="2"
SAMPLES="2 3 4"

for i in $(echo "${SAMPLES}"); do

  printf "Detecting domains in OSD${i}...\n"
  
  "${BIN}/run_bgc_profiler.bash" \
  "${OUTPUT_DIR}/OSD${i}_orfs.faa.gz" \
  "${OUTPUT_DIR}/out_bgc_profiler_osd${i}" \
  --barplots t \
  --intype prot \
  --nslots "${NSLOTS}" \
  --sample "osd${i}" \
  --verbose t \
  --overwrite t
  
done

```
After running the domain annotation you will have the results in:  
- **workdir/metagenomic_samples/out_bgc_profiler_osd2**   
- **workdir/metagenomic_samples/out_bgc_profiler_osd3**  
- **workdir/metagenomic_samples/out_bgc_profiler_osd4**  

Inside of each folder, we will find the files **se_bgc_dom.gz**,  **bgc_dom_counts.tsv**, and **bgc_class_abund.tsv**. These contain the domain annotation of the reads and the domain counts and class profiles. Let's have a look at the contents of the **bgc_dom_counts.tsv** file with _head_:

```bash
head out_bgc_profiler_osd2/bgc_dom_counts.tsv
```
We should see the following:

```
sample  domain  count
osd2    A.OX    132
osd2    AMP.binding     4940
osd2    Autoind_synth   3
osd2    Chal_sti_synt_N 3
osd2    Condensation    28
osd2    DUF692  6
osd2    Glyco_transf_28 59
osd2    Glycos_transf_1 376
osd2    Glycos_transf_2 379

```

And the **bgc_class_abund.tsv** file

```bash
head out_bgc_profiler_osd2/bgc_class_abund.tsv
```

These is how the first ten rows should look like:

```
sample  class   abund
osd2    amglyccycl      0
osd2    bacteriocin     25.9246895009242
osd2    blactam 0
osd2    butyrolactone   0
osd2    cyanobactin     0
osd2    ectoine 3.39633537981012
osd2    head_to_tail    0
osd2    hserlactone     7.1116113415479
osd2    indole  0
```

Since we are using the flag `--barplots t` to run **run_bgc_profiler.bash**, the script has also generate the domain and class barplots to easly visualize the data. 
If we run the following commands

```bash
xdg-open out_bgc_profiler_osd2/bgc_dom_counts.png
xdg-open out_bgc_profiler_osd2/bgc_class_abund.png
```
we should see these tow images:

**1. BGC domain counts barplot**
<p align="center">
  <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/bgc_dom_counts.png">
</p>

**2. BGC class abundance barplot**
<p align="center">
  <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/bgc_class_abund.png">
</p>

## 3. Assessing domain diversity in our samples

One interesting question to address when analyzing BGCs is what is the domain diversity in our samples. Samples with a higher diversity might harbor interesting variants with slightly different properties of the BGC classes we are interested in. BiG-MEx includes a module to compute the domain-specific diversity, based on the domain annotation. The analysis consists of the following steps:

1. Annotated reads are used to construct a targeted assembly of the domains using metaSPAdes 3.11 (Nurk et al., 2013) with default parameters.
2. Open Reading Frames (ORFs) are predicted on the resulting contigs with FragGeneScan 1.31 (Rho, Tang, & Ye, 2010).
3. Domain sequences are identified within the ORF amino acid sequences with hmmsearch from HMMER v3 (Eddy, 2011).
4. Domain nucleotide and amino acid sequences (hereafter DNS and DAAS, respectively) are extracted.
5. DAAS are clustered using MMseqs2 (Hauser, Steinegger, & Söding, 2016). We will refer to these clusters as operational domain units (ODUs).
6. Annotated unassembled reads are mapped on the DNS with BWA-MEM 0.7.17 (Li, 2013) and the sequence coverage is estimated. 
7. Based on this information, the abundance of the ODUs is computed and used to calculate the Shannon diversity index.

In addition to the diversity of the domains, we would also like to know how different are the domains identified in comparison to the reference domains present in the [MIBiG](https://mibig.secondarymetabolites.org/) database. To answer this question, BiG-MEx includes a workflow where the assembled domains are placed onto reference trees of BGC domains. The pipeline consists of the following steps:

1. Phylogenetic placements are performed by aligning a target metagenomic assembled domain to its reference Multiple Sequence Alignment (MSA) with MAFFT 7.429 (using --add option) (Yamada, Tomii, & Katoh, 2016).
2. Subsequently, this extended MSA together with its corresponding reference tree, are used as the input to run pplacer v1.1 (F. A. Matsen, Kodner, & Armbrust, 2010), which generates the phylogenetic placements.

As an example for the tutorial we will explore the **acyltransferase** (PKS_AT) and the **keto-synthase** (PKS_KS) domains from the [**Polyketide synthase**](https://en.wikipedia.org/wiki/Polyketide_synthase) BGC class. From Wikipedia: 

> Polyketide synthases are an important source of naturally occurring small molecules used for chemotherapy.[3] For example, many of the commonly used antibiotics, such as tetracycline and macrolides, are produced by polyketide synthases. Other industrially important polyketides are sirolimus (immunosuppressant), erythromycin (antibiotic), lovastatin (anticholesterol drug), and epothilone B (anticancer drug).

> Only about 1% of all known molecules are natural products, yet it has been recognized that almost two thirds of all drugs currently in use are at least in part derived from a natural source. This bias is commonly explained with the argument that natural products have co-evolved in the environment for long time periods and have therefore been pre-selected for active structures. Polyketide synthase products include lipids with antibiotic, antifungal, antitumor, and predator-defense properties; however, many of the polyketide synthase pathways that bacteria, fungi and plants commonly use have not yet been characterized. Methods for the detection of novel polyketide synthase pathways in the environment have therefore been developed. Molecular evidence supports the notion that many novel polyketides remain to be discovered from bacterial sources.  

Polyketide synthases look like a nice target to look in our metagenomes. The module __bgc_dom_meta_div__ calculates the domain diversity in a metagenome and performs the phylogenetic placement. Its docker image is nicely wrapped in the script **run_bgc_dom_div.bash**

We will add the sample name to the **se_bgc_dom.gz** (UProC output) file from each study (it will result as **se_bgc_dom_osd1.gz**), and we will move it to the working directory. Given that we are using Docker, all input files must be in the same directory.

```bash
for i in $(echo "${SAMPLES}"); do

  mv "${OUTPUT_DIR}/out_dom_annot_osd${i}"/se_bgc_dom.gz \
  "${OUTPUT_DIR}/se_bgc_dom_osd${i}".gz
  
done
```

Now we can run the wrapper of **bgc_dom_div** in **meta** mode as follows:

```bash
for i in $(echo "${SAMPLES}"); do

  "${BIN}/run_bgc_dom_div.bash" meta \
  "${OUTPUT_DIR}/se_bgc_dom_osd${i}".gz \
  "${OUTPUT_DIR}/OSD${i}_R1_shotgun_workable.fastq.gz" \
  "${OUTPUT_DIR}/OSD${i}_R2_shotgun_workable.fastq.gz" \
  "${OUTPUT_DIR}/out_dom_div_osd${i}" \
  --blast t \
  --identity 0.5 \
  --plot_tree t \
  --only_rep t \
  --coverage t \
  --nslots "${NSLOTS}" \
  --verbose t \
  --domains PKS_KS,PKS_AT 2>&1 | tee bgc_dom_div_osd${i}.log
  
done
```
>Running **run_bgc_dom_div.bash** with `--verbose t` will produce a lot of output on your screen. You can capture it with **tee** `| tee bgc_dom_div_osd${i}.log`. Tee will show the output on the screen while saving it on a file.

If you run the command `./run_bgc_dom_div.bash meta . . . --help`, you will have a brief explanation of all parameters used. To save you time, here there are some of the most important parameters:

- **--blast**: This will tell the module to blast the assembled domains against the reference databases
- **--identity**: The clustering minimum identity (default 0.7) used by MMseqs2
- **--plot_tree**: Place sequences onto reference tree and plot the resulting tree
- **--only_rep**: Place only representative cluster domain sequences onto reference tree
- **--coverage**: Use coverage to compute diversity
- **--domains**: Target domain names as a comma-separated list
- **--nslots**: Number of cores for metaSPAdes, FragGeneScan, hmmsearch, mmseqs cluster, bwa mem and, samtools

The workflow generates many files as output. These are found under:  
- **tutorial/metagenomic_samples/out_dom_div_osd2**  
- **tutorial/metagenomic_samples/out_dom_div_osd3**  
- **tutorial/metagenomic_samples/out_dom_div_osd4**  

Inside these folders there is also the output of the phylogenetic placement under:
- **tutorial/metagenomic_samples/out_dom_div_osd2/PKS_AT_tree_data**   
- **tutorial/metagenomic_samples/out_dom_div_osd2/PKS_KS_tree_data**   

We will use **tutorial/metagenomic_samples/out_dom_div_osd2** as an example. Interesting files/folders to look inside this folder are:

- **PKS_KS_cluster2abund.tsv**: This file contains the coverage calculated for each assembled domain
- **PKS_KS_summary_model_div_est.tsv**: This file contains the diversity estimates after running 100 iterations (in a real example use at least 500)
- **PKS_AT_violin_div_est.pdf**: The distribution of the values in the diversity estimation. This can give us an idea of possible biases in the estimates
-**PKS_AT_tree_data/PKS_AT_placements_tree.pdf**: A plot with the placed assembled domains onto the PKS_AT reference tree

Let's have a look at the estimated diversities file with:
```bash
cat metagenomic_samples/out_dom_div_osd2/PKS_KS_summary_model_div_est.tsv
```
| |value|
|:---:|:----:|
|diversity|2.782|
|mean|1.988|
|sd|0.79|

And the plots of the placements look like:  

<p align="center">
<b>Placed PKS_KS sequences from sample OSD2</b><a href="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_KS_placements_tree_osd2.pdf"> [Large image]</a> 
<img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_KS_placements_tree_osd2.png">
</p>

<p align="center">
<b>Placed PKS_AT sequences from sample OSD2</b><a href="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_AT_placements_tree_osd2.pdf"> [Large image]</a> 
<img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_AT_placements_tree_osd2.png">
</p>

We can explore our log files to gather extra information, for example, if we do:
```bash 
grep 'not enough sequences found' bgc_dom_div_osd*.log
```
we will learn that there are not enough PKS_KS sequences in sample OSD4 to perform the analysis.  
> bgc_dom_div_sample_osd4.log:Not enough PKS_KS sequences found: 1

Now the results are split by sample. This can be useful to answer certain questions, but being able to combine multiple samples will help us to get a better understanding of what's going on in our set of metagenomes. We can use the generated output using the __meta__ mode and merge our results with the wrapper of **bgc_dom_meta_div** using the __merge__ mode as follows. First for the PKS_KS domain:

```bash

"${BIN}/run_bgc_dom_div.bash" merge \
"${OUTPUT_DIR}/out_dom_div_osd2","${OUTPUT_DIR}/out_dom_div_osd3" \
"${OUTPUT_DIR}/out_dom_merged_div_osd_PKS_KS" \
--domain PKS_KS \
--num_iter 50 \
--sample_increment 20 \
--plot_rare_curve t \
--plot_tree t \
--only_rep t \
--nslots "${NSLOTS}" \
--verbose t 2>&1 | tee bgc_dom_div_merge_PKS_KS.log

```
And for the PKS_AT domain:
```bash

"${BIN}/run_bgc_dom_div.bash" merge \
"${OUTPUT_DIR}/out_dom_div_osd2","${OUTPUT_DIR}/out_dom_div_osd3",\
"${OUTPUT_DIR}/out_dom_div_osd4" \
"${OUTPUT_DIR}/out_dom_merged_div_osd_PKS_AT" \
--domain PKS_AT \
--num_iter 50 \
--sample_increment 20 \
--plot_rare_curve t \
--plot_tree t \
--only_rep t \
--nslots "${NSLOTS}" \
--verbose t 2>&1 | tee bgc_dom_div_merge_PKS_AT.log

```
Let's have a look at the files generated using the __merge__ module for the PKS_AT domain. Now the estimated diversities file contains:

```bash
cat metagenomic_samples/out_dom_merged_div_osd_PKS_AT/PKS_AT_summary_model_div_est.tsv
```

|sample_id|mean|sd|
|:----:|:----:|:----:|
out_dom_div_osd2|3.1881636295051|0.488890919447265
out_dom_div_osd3|3.07123212128466|0.515771897946001
out_dom_div_osd4|2.52139202824635|0.636962514487899

To compare the domain diversity between samples, we have the rarefaction plot `metagenomic_samples/out_dom_merged_div_osd_PKS_AT/PKS_AT_rare_div_est.pdf`  

<p align="center">
<b>Shannon diversity rarefaction plot <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_AT_rare_div_est.png">
</p>

We also have the modeled diversity plot `metagenomic_samples/out_dom_merged_div_osd_PKS_AT/PKS_AT_model_div_est.pdf`  

<p align="center">
<b>Shannon diversity model plot <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_AT_model_div_est.png">
</p>

It may be useful to analyze the phylogenetic placement of all the samples together. You can find the integrated placement under `metagenomic_samples/out_dom_merged_div_osd_PKS_AT/PKS_AT_tree_data/`, including the tree plot.

<p align="center">
<b>Placed PKS_AT sequences from all samples </b><a href="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_AT_placements_tree_osd2_osd3_osd4.pdf"> [Large image]</a> 
<img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_AT_placements_tree_osd2_osd3_osd4.png">
</p>

## 4. run the BGC class model predictions 

Lastly, we will run the bgc_class_pred image. Using the BGC domains previously annotated as an input, this image generates the BGC class abundance prediction using the [bgcpred](https://github.com/pereiramemo/bgcpred) R package. For this, we will use the Marine-RM models, which can be downloaded from [here](https://github.com/pereiramemo/BiG-MEx/wiki/Models-download-and-evaluation).
 
Download the models.

```bash
wget -P "${OUTPUT_DIR}" \
https://github.com/pereiramemo/BiG-MEx/wiki/files/Marine-RM_model.RData

```
Again, since we are using Docker, the counts.tbl and Marin-RM_model.RData have to be in the same folder.

```bash
for i in $(echo "${SAMPLES}"); do

  cp "${OUTPUT_DIR}/out_dom_annot_osd${i}/counts.tbl" \
  "${OUTPUT_DIR}/counts_osd${i}.tbl"
  
done

```
Predict the BGC class abundance profiles.

```bash

for i in $(echo "${SAMPLES}"); do

"${BIN}/run_bgc_class_pred.bash" \
  "${OUTPUT_DIR}/counts_osd${i}.tbl" \
  "${OUTPUT_DIR}/Marine-RM_model.RData" \
  "${OUTPUT_DIR}/out_class_pred_osd${i}" \
  --overwrite t \
  --verbose t 2>&1 | tee bgc_class_pred_osd"${i}".log 

done

```

You will find the predicted abundance tables and plots under `metagenomic_samples/out_class_pred_osd*/`   

**OSD2**
<p align="center">
  <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/bgc_class_pred_osd2.png">
</p>

**OSD3**
<p align="center">
  <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/bgc_class_pred_osd3.png">
</p>

**OSD4**
<p align="center">
  <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/bgc_class_pred_osd4.png">
</p>

## 5. Bibliography

Eddy, S. R. (2011). Accelerated profile HMM searches. PLoS Computational Biology, 7(10), e1002195. http://doi.org/10.1371/journal.pcbi.1002195

Hauser, M., Steinegger, M., & Söding, J. (2016). MMseqs software suite for fast and deep clustering and searching of large protein sequence sets. Bioinformatics, 32(9), 1323–1330. http://doi.org/10.1093/bioinformatics/btw006

Li, H. (2013). Aligning sequence reads, clone sequences and assembly contigs with BWA-MEM, 0(0), 1–3. http://doi.org/arXiv:1303.3997 [q-bio.GN]

Matsen, F. A., Kodner, R. B., & Armbrust, E. V. (2010). pplacer: linear time maximum-likelihood and Bayesian phylogenetic placement of sequences onto a fixed reference tree. BMC Bioinformatics, 11(1), 538. http://doi.org/10.1186/1471-2105-11-538

Meinicke, P. (2014). UProC: tools for ultra-fast protein domain classification. Bioinformatics, (December 2014), 1–7. http://doi.org/10.1093/bioinformatics/btu843

Nurk, S., Bankevich, A., Antipov, D., Gurevich, A., Korobeynikov, A., Lapidus, A., … Pevzner, P. A. (2013). Assembling genomes and mini-metagenomes from highly chimeric reads. In Lecture Notes in Computer Science (including subseries Lecture Notes in Artificial Intelligence and Lecture Notes in Bioinformatics) (Vol. 7821 LNBI, pp. 158–170). Springer, Berlin, Heidelberg. http://doi.org/10.1007/978-3-642-37195-0_13

Rho, M., Tang, H., & Ye, Y. (2010). FragGeneScan: Predicting genes in short and error-prone reads. Nucleic Acids Research, 38(20), e191. http://doi.org/10.1093/nar/gkq747

Weber, T., Blin, K., Duddela, S., Krug, D., Kim, H. U., Bruccoleri, R., … Medema, M. H. (2015). antiSMASH 3 . 0 –– a comprehensive resource for the genome mining of biosynthetic gene clusters, 1–7. http://doi.org/10.1093/nar/gkv437

Yamada, K. D., Tomii, K., & Katoh, K. (2016). Application of the MAFFT sequence alignment program to large data - Reexamination of the usefulness of chained guide trees. Bioinformatics, 32(21), 3246–3251. http://doi.org/10.1093/bioinformatics/btw412
