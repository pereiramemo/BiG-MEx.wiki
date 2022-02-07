# Getting started
## 0. Installing BiG-MEx
In case you haven't installed BiG-MEx yet, we show the commands to install it. First, we will create a folder where we will run the tutorial:

```bash
mkdir bigmex_tutorial/
cd bigmex_tutorial
```

Once we move into the newly created folder, we can download the scripts. In this example, we will be using the scripts based on docker. 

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
In this example, we will run BiG-MEx to analyze three different metagenomic samples of the [Ocean Sampling Day campaign 2014](https://www.microb3.eu/osd.html): OSD2, 3, and 4.

First, we download and decompress the (already preprocessed) metagenomic merged and unmerged sequence data.

```bash
wget "https://media.githubusercontent.com/media/pereiramemo/BiG-MEx/master/data/metagenomic_samples.tar.gz"
tar xzfv metagenomic_samples.tar.gz 
```

## 2. Annotating the BGC domains and generating the domain counts and class abundance profiles
BiG-MEx uses [UProC](http://uproc.gobics.de/) 1.2.0 software (Meinicke, 2014) to classify short-read sequences into BGC domains. For this task, UProC has been trained with manually curated amino acid sequences of 150 antiSMASH hidden Markov model profiles (HMMs) (Weber et al., 2015).  
From the BGC domain annotation, we create the domain counts profile, which is then used as an input to estimate the BGC class abundance profile using [bgcpred](https://github.com/pereiramemo/bgcpred) R package. In this example, we will use the Marine BGC class abundance models to estimate the abundance profile, which can be downloaded from [here](https://github.com/pereiramemo/BiG-MEx/wiki/Models-download-and-evaluation).

For more accurate analyses, we recommend predicting the Open Reading Frames (ORFs) on the short-read sequences and annotating the BGC domains on the predicted ORF amino acid sequences. You could use [FragGeneScanPlusPLus](https://github.com/unipept/FragGeneScanPlusPlus) for this task, which is very accurate and fast. However, for this tutorial, we included the predicted ORFs (i.e., OSD*_orfs.faa) in metagenomic_samples.tar.gz.

The module of BiG-MEx in charge of the mentioned tasks is **bgc_profiler**. The previously downloaded script **run_bgc_profiler.bash** is a convenient wrapper to run this module implemented as a docker container.  

Let's first create a directory to place all the outputs generated and download the BGC class models.

```bash
WORKDIR=$(pwd)
mkdir "${WORKDIR}/output_dirs"

wget "https://github.com/pereiramemo/BiG-MEx/wiki/files/Marine-RM_model.RData" \
-P "${WORKDIR}/metagenomic_samples"
```
Note that we saved the BGC class models in the `metagenomic_samples` folder. The reason is that all input files used to run the container must be in the same directory.  
Now we run the `run_bgc_profiler.bash`.

```bash
INPUT_DIR="${WORKDIR}/metagenomic_samples"
OUTPUT_DIR="${WORKDIR}/output_dirs"
NSLOTS="2"
SAMPLES="2 3 4"

for i in $(echo "${SAMPLES}"); do

  printf "Detecting domains in OSD${i}...\n"
  
  "${WORKDIR}/run_bgc_profiler.bash" \
  "${INPUT_DIR}/OSD${i}_orfs.faa.gz" \
  "${INPUT_DIR}/Marine-RM_model.RData" \
  "${OUTPUT_DIR}/out_bgc_profiler_osd${i}" \
  --barplots t \
  --intype prot \
  --nslots "${NSLOTS}" \
  --sample "osd${i}" \
  --verbose t \
  --overwrite t
  
done

```
After running the domain and class profiling the following directories were created:  
```
"${OUTPUT_DIR}"/out_bgc_profiler_osd2 
"${OUTPUT_DIR}"/out_bgc_profiler_osd3  
"${OUTPUT_DIR}"/out_bgc_profiler_osd4
```

Inside of each folder, we will find the files **se_bgc_dom.gz**,  **bgc_dom_counts.tsv**, and **bgc_class_abund.tsv**. These contain the domain annotation of the reads and the domain counts and class profiles. Let's have a look at the content of the **bgc_dom_counts.tsv** file with _head_:

```bash
head "${OUTPUT_DIR}"/out_bgc_profiler_osd2/bgc_dom_counts.tsv
```

Output:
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

And at the **bgc_class_abund.tsv** file

```bash
head "${OUTPUT_DIR}"/out_bgc_profiler_osd2/bgc_class_abund.tsv
```

Output:
```
sample  class   abundance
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

Since we are using the flag `--barplots t` to run **run_bgc_profiler.bash**, the script has also generated the domain and class bar plots to easily visualize the data. We can see these with the following commands:

```bash
xdg-open "${OUTPUT_DIR}"/out_bgc_profiler_osd2/bgc_dom_counts.png
xdg-open "${OUTPUT_DIR}"/out_bgc_profiler_osd2/bgc_class_abund.png
```
Output:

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

1. Annotated reads are used to construct a targeted assembly of the domains using metaSPAdes (Nurk et al., 2013).
2. Open Reading Frames (ORFs) are predicted on the resulting contigs with FragGeneScan (Rho, Tang, & Ye, 2010).
3. Domain sequences are identified within the ORF amino acid sequences with hmmsearch from HMMER (Eddy, 2011).
4. Domain nucleotide and amino acid sequences (hereafter DNS and DAAS, respectively) are extracted.
5. DAAS are clustered using MMseqs2 (Hauser, Steinegger, & Söding, 2016). We will refer to these clusters as operational domain units (ODUs).
6. Annotated unassembled reads are mapped on the DNS with BWA-MEM (Li, 2013) and the sequence coverage is estimated. 
7. Based on this information, the abundance of the ODUs is computed and used to calculate the Shannon diversity index.

In addition to the diversity of the domains, we would also like to know how different are the domains identified in comparison to the reference domains present in the [MIBiG](https://mibig.secondarymetabolites.org/) database. To answer this question, BiG-MEx includes a workflow where the assembled domains are placed onto reference phylogenies of BGC domains. The pipeline consists of the following steps:

1. Phylogenetic placements are performed by aligning a target metagenomic assembled domain to its reference Multiple Sequence Alignment (MSA) with MAFFT (Yamada, Tomii, & Katoh, 2016).
2. Subsequently, this extended MSA together with its corresponding reference phylogeny, are used as the input to run pplacer (F. A. Matsen, Kodner, & Armbrust, 2010), which generates the phylogenetic placements.

As an example for the tutorial we will explore the **acyltransferase** (PKS_AT) and the **keto-synthase** (PKS_KS) domains from the [**Polyketide synthase**](https://en.wikipedia.org/wiki/Polyketide_synthase) BGC class. From Wikipedia: 

> Polyketide synthases are an important source of naturally occurring small molecules used for chemotherapy.[3] For example, many of the commonly used antibiotics, such as tetracycline and macrolides, are produced by polyketide synthases. Other industrially important polyketides are sirolimus (immunosuppressant), erythromycin (antibiotic), lovastatin (anticholesterol drug), and epothilone B (anticancer drug).

> Only about 1% of all known molecules are natural products, yet it has been recognized that almost two thirds of all drugs currently in use are at least in part derived from a natural source. This bias is commonly explained with the argument that natural products have co-evolved in the environment for long time periods and have therefore been pre-selected for active structures. Polyketide synthase products include lipids with antibiotic, antifungal, antitumor, and predator-defense properties; however, many of the polyketide synthase pathways that bacteria, fungi and plants commonly use have not yet been characterized. Methods for the detection of novel polyketide synthase pathways in the environment have therefore been developed. Molecular evidence supports the notion that many novel polyketides remain to be discovered from bacterial sources.  

Indeed, polyketide synthases are an interesting target to study. The module __meta_bgc_dom_div__ calculates the domain diversity in a metagenome and performs the phylogenetic placement. Its docker image is nicely wrapped in the script **run_bgc_dom_div.bash**.

We will add the sample name to the **se_bgc_dom.gz** (i.e., UProC output) file from each study (e.g., **se_bgc_dom_osd1.gz**), and we will move it to the `metagenomic_samples` directory. Again, given that we are using Docker, all input files must be in the same directory.

```bash
for i in $(echo "${SAMPLES}"); do

  mv "${OUTPUT_DIR}/out_bgc_profiler_osd${i}"/se_bgc_dom.gz \
     "${INPUT_DIR}/se_bgc_dom_osd${i}".gz
  
done
```

Now we can run the wrapper of **bgc_dom_div** in **meta** mode as follows:

```bash
for i in $(echo "${SAMPLES}"); do

  "${WORKDIR}/run_bgc_dom_div.bash" meta \
  "${INPUT_DIR}/se_bgc_dom_osd${i}".gz \
  "${INPUT_DIR}/OSD${i}_R1_shotgun_workable.fastq.gz" \
  "${INPUT_DIR}/OSD${i}_R2_shotgun_workable.fastq.gz" \
  "${OUTPUT_DIR}/out_dom_div_osd${i}" \
  --blast t \
  --identity 0.5 \
  --plot_tree t \
  --only_rep t \
  --coverage t \
  --nslots "${NSLOTS}" \
  --verbose_all t \
  --domains PKS_KS,PKS_AT 2>&1 | tee "${OUTPUT_DIR}/bgc_dom_div_osd${i}_meta.log"
  
done
```
Running **run_bgc_dom_div.bash** with `--verbose_all t` will produce a lot of output on your screen. You can capture it with **tee** `| tee "${OUTPUT_DIR}/bgc_dom_div_osd${i}.log"`. Tee will show the output on the screen while saving it on a file.

The workflow generates many files as output. These are found under:  

```
"${OUTPUT_DIR}"/out_dom_div_osd2
"${OUTPUT_DIR}"/out_dom_div_osd3
"${OUTPUT_DIR}"/out_dom_div_osd4
```

Inside these folders there is also the output of the phylogenetic placement:
```
"${OUTPUT_DIR}"/out_dom_div_osd2/PKS_AT_tree_data   
"${OUTPUT_DIR}"/out_dom_div_osd2/PKS_KS_tree_data
```

We will use `${OUTPUT_DIR}/out_dom_div_osd2` as an example. Interesting files/folders to look inside this folder are:

- **PKS_KS_cluster2abund.tsv**: This file contains the coverage calculated for each assembled domain
- **PKS_KS_summary_model_div_est.tsv**: This file contains the diversity estimates after running 100 iterations (in a real example use at least 500)
- **PKS_AT_hist_div_est.pdf**: The distribution of the values in the diversity estimation. This can give us an idea of possible biases in the estimates
- **PKS_AT_tree_data/PKS_AT_placements_tree.pdf**: A plot with the placed assembled domains onto the PKS_AT reference phylogeny

Let's have a look at the estimated diversities with:
```bash
cat "${OUTPUT_DIR}"/out_dom_div_osd2/PKS_KS_summary_model_div_est.tsv
```
Output:
```
index   value
diversity       2.783
mean    1.965
sd      0.778

```

And at the PKS_KS placed sequences:

```bash  
xdg-open "${OUTPUT_DIR}"/out_dom_div_osd2/PKS_KS_tree_data/PKS_KS_placements_tree.png
```

Output:
<p align="center">
  <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_KS_placements_tree_osd2.png">
</p>


We can explore our log files to gather extra information, for example, if we do:
```bash 
grep 'not enough sequences assembled' "${OUTPUT_DIR}"/bgc_dom_div_osd*_meta.log
```
we will learn that there are not enough PKS_KS assembled sequences in sample OSD4 to perform the analysis.  
> bgc_dom_div_osd4.log:Warning. PKS_KS: not enough sequences assembled (1). PKS_KS will not be analyzed

Now the results are split by sample. This can be useful to answer certain questions, but being able to combine multiple samples will help us to get a better understanding of what is going on in our set of metagenomes. We can use the generated output using the __meta__ mode and merge our results with the wrapper of **bgc_dom_meta_div** using the __merge__ mode as follows. 
Let's merge the domains diversity analysis of PKS_AT:

```bash

"${WORKDIR}/run_bgc_dom_div.bash" merge \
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
--verbose_all t 2>&1 | tee "${OUTPUT_DIR}/bgc_dom_div_merge_PKS_AT.log"

```
Let's have a look at the files generated using the __merge__ module for the PKS_AT domain. Now the estimated diversities file contains:

```bash
cat "${OUTPUT_DIR}/out_dom_merged_div_osd_PKS_AT/PKS_AT_summary_model_div_est.tsv"
```

Output:
```
sample_id   mean    sd  
out_dom_div_osd2    3.16458468922711    0.526852819151989
out_dom_div_osd3    3.07756579016478    0.495292151612368
out_dom_div_osd4    2.48329938650463    0.640653570992714
```

To compare the domain diversity between samples, we have the rarefaction plot `"${OUTPUT_DIR}"/out_dom_merged_div_osd_PKS_AT/PKS_AT_rare_div_est.png`  

<p align="center">
<b>Shannon diversity rarefaction plot <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_AT_rare_div_est_osd2.png">
</p>

We also have the modeled diversity plot `"${OUTPUT_DIR}"/out_dom_merged_div_osd_PKS_AT/PKS_AT_model_div_est.png`  

<p align="center">
<b>Shannon diversity model plot <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_AT_model_div_est_osd2.png">
</p>

It may be useful to analyze the phylogenetic placement of all the samples together. You can find the integrated placement under `"${OUTPUT_DIR}"/out_dom_merged_div_osd_PKS_AT/PKS_AT_tree_data/`, including the tree plot.

<p align="center">
<b>Placed ODU representative PKS_AT sequences onto reference tree <img src="https://github.com/pereiramemo/BiG-MEx/wiki/files/PKS_AT_placements_tree_osd2_osd3_osd4.png">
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
