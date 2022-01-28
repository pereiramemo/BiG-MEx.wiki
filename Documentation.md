The run_bgc_\*.bash scripts run docker images, which include all the code, dependencies, and data used in the analyses. We provide two different sets of run_bgc_\*.bash scripts, one to be executed with [docker](https://www.docker.com/) and the other with [singularity](https://sylabs.io/). When using the former, if your user is not in the [docker group](https://docs.docker.com/engine/installation/linux/linux-postinstall/#manage-docker-as-a-non-root-user) in Linux or Mac OS, the run_bgc_\*.bash scripts have to be executed with sudo.

Note: Expected running times for processing a one million reads metagenome in a desktop computer using two threads:  
run_bgc_profiler.bash: ~5 minutes  
run_bgc_dom_div.bash meta: ~1.5 minutes per domain  
run_bgc_dom_div.bash merge: ~1 minute per domain  

### 1. bgc_profiler
This first module runs [UProC](http://uproc.gobics.de/) using a BGC domain database to annotate the BGC domains and generate the domain counts profile. Then it uses the domain counts to estimate the BGC class abundance profile based on the [bgcpred](https://github.com/pereiramemo/bgcpred) R package.

#### See help
```
  Usage: run_bgc_profiler.bash <input files> <input models> <output directory> <options>
  
--help              print this help
--barplots t|f      create bar plots of the domain counts and class abundance (if estimated) profiles (default f)
--class_abund t|f   estimate the class abundance profile (default t)
--dom2class t|f     map classes to domain counts table (default f)
--intype CHAR       type of input data (must be prot or dna)
--nslots NUM        number of slots (UProC parameter; default 2)
--overwrite t|f     overwrite current directory (default f)
--sample CHAR       sample name (default metagenomeX)
--verbose t|f       reduced verbose (default t)
--verbose_all t|f   complete verbose (default f)

<input files> sequence data to annotate the BGC domains (up to three different files: R1 and R2 and/or single read fasta/fastq files)
<input models> BGC class abundance models (optional; .RData file)
<output directory> name of the output directory

```

#### Example

```
./run_bgc_profiler.bash \
metagenome_sampleX_R1.faa.gz \
metagenome_sampleX_R2.faa.gz \
out_dom_annot \
--intype prot \
--nslots 4 \
--overwrite t
--verbose t
```

#### Output
The files are found in `out_dom_annot` folder:

- **bgc_dom_counts.tsv**: BGC domain counts table. Columns are sample name, domain, and domain counts.  
- **bgc_class2domains_counts.tsv**: BGC domain counts table including the class name column. Columns are sample name, BGC class, domain, and domain counts.  
- **\*_bgc_dom.gz**: [UProC](http://uproc.gobics.de/) domain annotation output.  
- **bgc_dom_counts.png**: bar plot of BGC domain counts.__
- **bgc_class_abund.tsv**: BGC class abundance table. Columns are sample name, class, and class abundance.  

### 2. bgc_dom_div  

The **bgc_dom_div** has three different modes: amplicon, metagenome and merge.  
- **Amplicon mode (amp)**: it takes as an input an amplicon sample of one domain, it clusters the domain sequences, computes the Shannon diversity index, and places the sequences onto pre-computed reference trees.  
- **Metagenome mode (meta)**: it takes as an input metagenomic unassembled data and generates a targeted assembly of the domains. Subsequently, it clusters the assembled sequences, computes the Shannon diversity index, and places the sequences onto pre-computed reference trees.  
- **Merge mode**: it integrates the amplicon or metagenome mode results obtained for different samples to compute the diversity based on rarefied subsamples and performs the phylogenetic placement.  

#### See help: amplicon sample mode

```
./run_bgc_dom_div.bash amp . . . --help

  Usage: run_bgc_dom_div.bash amp <R> <output directory> <options>
  
--help                  print this help
--blast t|f             run blast against reference database (default f) 
--domain CHAR           target domain name
--font_size NUM         violin plot font size (default 5). R parameter
--font_tree_size NUM    tree plot font size (default 1). R parameter
--identity NUM          clustering minimum identity (default 0.7). mmseqs cluster parameter
--min_abund NUM         Minimum abundance. ODU with equal or lower abundance than NUM will be removed (default 1)
--num_iter NUM          number of iterations to estimate diversity distribution (default 100)
--only_rep t|f          place only representative cluster domain sequences onto reference tree (default t)
--plot_tree t|f         place sequences onto reference tree and generate plot
--plot_height NUM       violin plot height (default 3). R parameter
--plot_width NUM        violin plot width (default 3). R parameter
--plot_tree_height NUM  tree plot height (default 12). R parameter
--plot_tree_width NUM   tree plot width (default 14). R parameter
--pred_orfs t|f         predict Open Reading Frames (ORFs) (default t)
--nslots NUM            number of slots (default 2). FragGeneScan, and mmseqs cluster
--verbose t|f           run verbosely (default f)
--overwrite t|f         overwrite current directory (default f)

<R> is the amplicon sequence file (fasta or fastq)
<output directory> is the directory name to be used

```
#### Example

```
./run_bgc_dom_div.bash amp \
amplicon_sampleX.fasta.gz \
out_dom_amp_div \
--blast t \
--identity 0.5 \
--plot_tree t \
--only_rep t \
--nslots 2 \
--verbose t \
--domain PKS_KS \
--overwrite t
```

####  Output
For the amplicon sample of a domain (in this example PKS_KS) we get the 
following files found in `out_dom_amp_div`:

- **PKS_KS_cluster2abund.tsv**: Clustering output. Columns are cluster name, sequence id and abundance.  
- **PKS_KS_model_div_est.tsv**: Shannon diversity estimate for each iteration. Columns are domain name and diversity estimate.  
- **PKS_KS_violin_div_est.pdf**: Shannon diversity estimate violin plot.  
- **PKS_KS_dom_seqs.blout**: BLASTN output in tabular format [(-outfmt 6)](https://www.ncbi.nlm.nih.gov/books/NBK279684).  
- **PKS_KS_dom_seqs.faa**: Domain amino acid sequences identified in the  assembled data.  
- **PKS_KS_summary_model_div_est.tsv**: Diversity estimate, and diversity estimate mean and standard deviation.  
- **PKS_KS_tree_data/PKS_KS_placements_tree.pdf**: Phylogenetic tree image including the placed domain sequences.  
- **PKS_KS_tree_data/PKS_KS_query_info.csv**: Phylogenetic placement statistics.  
- **PKS_KS_tree_data/PKS_KS_query.jplace**: Phylogenetic tree including the placed domain sequences in jplace format.  
- **PKS_KS_tree_data/PKS_KS_query.newick**: Phylogenetic tree including the placed domain sequences in newick format.  
- **PKS_KS_tree_data/ref_added_query.align.fasta**: Multiple sequence alignement of domain sequences against the reference sequences.  

Note: the BGC reference domain sequences have the following format:  
**[ACC]-[COUNT]-[PROD]-[ABUND]**  
where ACC is the BGC MIBiG accession, COUNT is the domain annotation count 
within the BGC sequence, PROD is the main product name, and ABUND is the 
abundance of the domain after clustering.

#### See help: metagenomic sample mode
```
./run_bgc_dom_div.bash meta . . . --help

  Usage: run_bgc_dom_div.bash meta <input file> <R1> <R2> <SR> \
<output directory> <options>

--help                      print this help
--blast t|f                 run blast against reference database (default f)
--coverage t|f              use coverage to compute diversity (default f) 
--domains CHAR              target domain names: comma-separated list
--font_size NUM             violin plot font size (default 5). R parameter
--font_tree_size NUM        tree plot font size (default 1). R parameter
--identity NUM              clustering minimum identity (default 0.7). mmseqs cluster parameter
--num_iter NUM              number of iterations to estimate diversity distribution (default 100)
--output_assembly t|f       keep all assembly output files (default f)
--only_rep t|f              place only representative cluster domain sequences onto reference tree (default t)
--plot_tree t|f             place sequences onto reference tree and generate plot
--plot_height NUM           violin plot height (default 3). R parameter
--plot_width NUM            violin plot width (default 3). R parameter
--plot_tree_height NUM      tree plot height (default 12). R parameter
--plot_tree_width NUM       tree plot width (default 14). R parameter
--nslots NUM                number of slots (default 2). metaSPAdes, FragGeneScan, hmmsearch, mmseqs cluster, bwa mem, and samtools parameter  
--verbose t|f               run verbosely (default f)
--overwrite t|f             overwrite current directory (default f)

<input file> is the BGC domain annotation file generated by bgc_dom_annot (i.e,. *_bgc_dom.gz)
<R1>, <R2>, and <SR> are the sequence files (fasta or fastq) used to annotate the BGC domains with bgc_dom_annot
<output directory> is the directory name to be used

```

#### Example
```
./run_bgc_dom_div.bash meta \
pe_bgc_dom.gz \
metagenome_sampleX_R1.fasta.gz \
metagenome_sampleX_R2.fasta.gz \
out_dom_meta_div \
--blast t \
--identity 0.5 \
--plot_tree t \
--only_rep t \
--coverage t \
--nslots 2 \
--verbose t \
--domains PKS_KS,PKS_AT \
--overwrite t
```
  
####  Output
For each domain we get the following files found in `out_dom_meta_div`:

- **PKS_AT_cluster2abund.tsv**: Clustering output. Columns are cluster name, sequence id and abundance.  
- **PKS_AT_model_div_est.tsv**: Shannon diversity estimate for each iteration. Columns are domain name and diversity estimate.  
- **PKS_AT_violin_div_est.pdf**: Shannon diversity estimate violin plot.  
- **PKS_AT_dom_seqs.blout**: BLASTN output in tabular format [(-outfmt 6)](https://www.ncbi.nlm.nih.gov/books/NBK279684/#appendices.Options_for_the_commandline_a).  
- **PKS_AT_dom_seqs.faa**: Domain amino acid sequences identified in the assembled data.  
- **PKS_AT_summary_model_div_est.tsv**: Diversity estimate, and diversity estimate mean and standard deviation.  
- **PKS_AT_tree_data/PKS_AT_placements_tree.pdf**: Phylogenetic tree image including the placed domain sequences.  
- **PKS_AT_tree_data/PKS_AT_query_info.csv**: Phylogenetic placement statistics.  
- **PKS_AT_tree_data/PKS_AT_query.jplace**: Phylogenetic tree including the placed domain sequences in jplace format.  
- **PKS_AT_tree_data/PKS_AT_query.newick**: Phylogenetic tree including the placed domain sequences in newick format.  
- **PKS_AT_tree_data/ref_added_query.align.fasta**: Multiple sequence alignement of domain sequences against the reference sequences.  

Note: the BGC reference domain sequences have the following format:  
**[ACC]-[COUNT]-[PROD]-[ABUND]**  
where ACC is the BGC MIBiG accession, COUNT is the domain annotation count within the BGC sequence, PROD is the main product name, and ABUND is the abundance of the domain after clustering.

#### See help: merge mode
```
./run_bgc_dom_div.bash merge . . --help

  Usage: run_bgc_dom_div.bash merge <input directory 1>,<input directory 2>,<input directory 3> <output directory> <options>

--help                      print this help
--domain CHAR               name of target domain
--font_size NUM             font size in rarefaction plot (default 10). R parameter
--font_tree_size NUM        plot font size in tree plot (default 1). R parameter
--identity NUM              clustering minimum identity (default 0.7). mmseqs cluster parameter 
--num_iter NUM              number of iterations in each random subsampling (default 100)
--only_rep t|f              place only representative cluster domain sequences onto reference tree (default t)
--plot_rare_curve t|f       make rare curve plot (default f)
--plot_height NUM           plot height (default 4). R parameter
--plot_width NUM            plot width (default 8). R parameter
--plot_tree t|f             place sequences onto reference tree and generate plot (default f)
--plot_tree_height NUM      tree plot height (default 12). R parameter
--plot_tree_width NUM       tree plot width (default 14). R parameter
--sample_increment NUM      increment in rarefaction (default 50)
--nslots NUM                number of slots (default 2). mmseqs cluster parameter
--verbose NUM               run verbosely (default f)
--overwrite t|t             overwrite current directory (default f)

<input directory 1>,<input directory 2>,<input directory 3> is a comma-separated list of output directories generated by bgc_dom_div using the amp or meta modes
<output directory> is the directory name to be used

```
Note: the clustering minimum identity is only used for the rarefaction and diversity modeling. The representative sequences placed onto the tree, are obtained from the `run_bgc_dom_div.bash amp` or `run_bgc_dom_div.bash meta` clustering. This way all ODUs are composed of sequences from the same sample.

#### Example
```
./run_bgc_dom_div.bash merge \
out_dom_meta_div-1,out_dom_meta_div-2,out_dom_meta_div-3 \
out_dom_merged_div_PKS_AT \
--domain PKS_AT \
--num_iter 50 \
--sample_increment 20 \
--plot_rare_curve t \
--plot_tree t \
--only_rep t \
--nslots 2 \
--overwrite t \
--verbose t
```

#### Output
The files are found in `out_dom_merged_div_PKS_AT` folder:

- **PKS_AT_cluster2abund.tsv**: Integrated clustering output. Columns are cluster name, sample, sequence id and abundance.  
- **PKS_AT_model_div_est.pdf**: Shannon diversity estimates plot.  
- **PKS_AT_model_div_est.tsv**: Shannon diversity estimate for each iteration. Columns are sample name and diversity estimate.  
- **PKS_AT_rare_div_est.pdf**: Shannon diversity estimate rarefaction plot.  
- **PKS_AT_rare_div_est.tsv**: Shannon diversity estimates in rarefaction. Columns are sample name, subsample id, sample size, and Shannon diversity estimate.  
- **PKS_AT_tree_data/PKS_AT_placements_tree.pdf**: Phylogenetic tree image including the placed domain sequences from all samples.  
- **PKS_AT_tree_data/PKS_AT_query_info.csv**: Phylogenetic placement statistics.  
- **PKS_AT_tree_data/PKS_AT_query.jplace**: Phylogenetic tree including the placed domain sequences from all the samples in jplace format.  
- **PKS_AT_tree_data/PKS_AT_query.newick**: Phylogenetic tree including the placed domain sequences from all the samples in newick format.  
- **PKS_AT_tree_data/PKS_AT/ref_added_query.align.fasta**: Multiple sequence alignment of domains sequences from all samples, against the reference sequences.  

### 3. bgc_class_pred
This module is based on the [bgcpred](https://github.com/pereiramemo/bgcpred) R package, which includes a library of BGC class abundance models. Based on the domain profile generated by bgc_dom_annot, this module computes the BGC class abundance profile.

#### See help
```
./run_bgc_class_pred.bash . . --help

  Usage: run_bgc_class_pred.bash <input file> <input models> <output directory> <options>

--help                      print this help
--convert2relative t|f      convert profile to relative counts (default f)
--verbose t|f               run verbosely (default f)
--overwrite t|f             overwrite current directory (default f)

<input file> is the BGC domain counts table generated by bgc_dom_annot (i.e., counts.tbl)
<input models> are the BGC class abundance models (R object)
<output directory> is the directory name to be used

```

#### Example
```
./run_bgc_class_pred.bash \
out_dom_annot/counts.tbl \
out_class_pred \
--overwrite t \
--verbose t
```

#### Output
The output folder `out_class_pred` will contain:

- **bgc_class_pred.pdf**: Prediction output. BGC class abundance barplot.  
- **bgc_class_pred.tsv**: Prediction output. BGC class abundance table.  

