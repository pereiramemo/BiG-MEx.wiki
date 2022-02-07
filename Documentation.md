The run_bgc_\*.bash scripts run docker images, which include all the code, dependencies, and data used in the analyses. We provide two different sets of run_bgc_\*.bash scripts, one to be executed with [docker](https://www.docker.com/) and the other with [singularity](https://sylabs.io/). When using the former, if your user is not in the [docker group](https://docs.docker.com/engine/installation/linux/linux-postinstall/#manage-docker-as-a-non-root-user) in Linux or Mac OS, the run_bgc_\*.bash scripts have to be executed with sudo.

Note: Expected running times for processing a one million reads metagenome in a desktop computer using two threads:  
run_bgc_profiler.bash: ~5 minutes  
run_bgc_dom_div.bash meta: ~1.5 minutes per domain  
run_bgc_dom_div.bash merge: ~1 minute per domain  

### 1. bgc_profiler
This first module runs [UProC](http://uproc.gobics.de/) to annotate the BGC domains and generates the domain counts profile. Then, it uses the domain counts to estimate the BGC class abundance profile based on the [bgcpred](https://github.com/pereiramemo/bgcpred) R package.

#### See help
```
./run_bgc_profiler.bash --help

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

<input files> sequence data to annotate the BGC domains (R1 and R2 or single read fasta/fastq files)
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
`run_bgc_profiler.bash` generates an output directory with the following files:

- **bgc_dom_counts.tsv**: BGC domain counts profile. Columns are sample name, domain name, and domain counts.  
- **bgc_dom_counts.png**: bar plot of the BGC domain counts.  
- **bgc_class2dom_counts.tsv**: BGC domain counts table including the class name column. Columns are sample name, class name, domain name, and domain counts.  
- **\*_bgc_dom.gz**: [UProC](http://uproc.gobics.de/) domain annotation output.  
- **bgc_class_abund.tsv**: BGC class abundance profile. Columns are sample name, class name, and class abundance.  
- **bgc_class_abund.png**: bar plot of the BGC class abundances.  

Note: the **bgc_class2dom_counts.tsv**, the **bgc_dom_counts.png**, and the **bgc_class_abund.png** files will not be generated when using default parameters.

### 2. bgc_dom_div  

The **bgc_dom_div** has two different modes: metagenome and merge.  
- **Metagenome mode (meta)**: it takes as an input metagenomic unassembled data and generates a targeted assembly of the domains. Subsequently, it clusters the assembled sequences into Operational Domain Units (ODUs), computes the ODU Shannon diversity, and places the domain assembled sequences onto pre-computed reference phylogenies.  

- **Merge mode (merge)**: it merges the domain diversity analysis of different samples produced by `run_bgc_dom_div.bash meta`. It computes the rarefied diversity of ODUs and performs the phylogenetic placement of the assembled domains to compare the domain diversity and composition of different samples. Note: the rarefication is performed based on a new ODU clustering integrating all samples and the phylogenetic placement is performed using the ODU sample-specific clustering (obtained with `run_bgc_dom_div.bash meta`).  

#### See help: metagenomic sample mode
```
./run_bgc_dom_div.bash meta --help

  Usage: run_bgc_dom_div.bash meta <annotation file> <sequence files> <output directory> <options>

--help                      print this help
--blast t|f                 run blast against reference database (default f)
--coverage t|f              use coverage to compute diversity (default f) 
--domains CHAR              target domain names: comma-separated list
--font_size NUM             histogram plot font size (default 5). R parameter
--font_tree_size NUM        tree plot font size (default 1). R parameter
--identity NUM              clustering minimum identity (default 0.7). MMseqs2 parameter
--nslots NUM                number of slots (default 2). metaSPAdes, FragGeneScan, hmmsearch, MMseqs2, BWA-MEM, and Samtools parameter
--num_iter NUM              number of iterations to estimate diversity distribution (default 100)
--only_rep t|f              place only representative cluster domain sequences onto reference tree (default t)
--output_assembly t|f       keep all assembly output files (default f)
--overwrite t|f             overwrite current directory (default f)
--plot_height NUM           histogram plot height (default 3). R parameter
--plot_hist t|f             plot histogram of Shannon diversity index distribution (default f)
--plot_tree t|f             place sequences onto reference tree and generate plot (default f)
--plot_tree_height NUM      tree plot height (default 12). R parameter
--plot_tree_width NUM       tree plot width (default 14). R parameter
--plot_width NUM            histogram plot width (default 3). R parameter
--verbose t|f               reduced verbose (default t)
--verbose_all t|f           complete verbose (default f)

<annotation file> BGC domain annotation file generated by run_bgc_profiler.bash (i.e,. *_bgc_dom.gz)
<sequence files> R1, R2, and/or SR sequence files (fasta/fastq) used to annotate the BGC domains with run_bgc_profiler.bash
<output directory> name of the output directory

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
`run_bgc_dom_div.bash meta` creates an output directory with the following files generated for each domain that is analyzed:

- **DOMAIN_cluster2abund.tsv**: Clustering output. Columns are cluster name, sequence id, and abundance.  
- **DOMAIN_model_div_est.tsv**: Shannon diversity estimate for each iteration. Columns are domain name and diversity estimate.  
- **DOMAIN_hist_div_est.png**: Histogram plot of Shannon diversity estimates.  
- **DOMAIN_dom_seqs.blout**: BLASTN output in tabular format [(-outfmt 6)](https://www.ncbi.nlm.nih.gov/books/NBK279684/#appendices.Options_for_the_commandline_a).  
- **DOMAIN_dom_seqs.faa**: Domain amino acid sequences identified in the assembled data.  
- **DOMAIN_summary_model_div_est.tsv**: Diversity estimate, and diversity mean and standard deviation.  
- **DOMAIN_tree_data/DOMAIN_placements_tree.png**: Phylogenetic tree image including the placed domain sequences.  
- **DOMAIN_tree_data/DOMAIN_query_info.csv**: Phylogenetic placement statistics.  
- **DOMAIN_tree_data/DOMAIN_query.jplace**: Phylogenetic tree including the placed domain sequences in jplace format.  
- **DOMAIN_tree_data/DOMAIN_query.newick**: Phylogenetic tree including the placed domain sequences in newick format.  
- **DOMAIN_tree_data/ref_added_query.align.fasta**: Multiple sequence alignement of domain sequences against the reference sequences.  

Note: the BGC reference domain sequences have the following format:  
**[ACC]-[COUNT]-[PROD]-[ABUND]**  
where ACC is the BGC MIBiG accession, COUNT is the domain annotation count within the BGC sequence, PROD is the main product name, and ABUND is the abundance of the domain after clustering.

Note2: the **DOMAIN_hist_div_est.png**, and the phylogenetic placement files (i.e., **DOMAIN_tree_data/\*** files) will not be generated using default parameters.

#### See help: merge mode
```
./run_bgc_dom_div.bash merge --help

  Usage: run_bgc_dom_div.bash merge <input directory 1>,<input directory 2>,<input directory 3> <output directory> <options>

--help                      print this help
--domain CHAR               name of target domain
--font_size NUM             font size in rarefaction plot (default 10). R parameter
--font_tree_size NUM        font size in tree plot (default 1). R parameter
--identity NUM              clustering minimum identity (default 0.7). MMseqs2 cluster parameter 
--num_iter NUM              number of iterations in each random subsampling (default 100)
--only_rep t|f              place only representative cluster domain sequences onto reference tree (default t)
--overwrite t|t             overwrite current directory (default f)
--plot_rare_curve t|f       create rare curve plot (default f)
--plot_height NUM           plot height (default 4). R parameter
--plot_width NUM            plot width (default 8). R parameter
--plot_tree t|f             place sequences onto reference tree and generate plot (default f)
--plot_tree_height NUM      tree plot height (default 12). R parameter
--plot_tree_width NUM       tree plot width (default 14). R parameter
--sample_increment NUM      increment in rarefaction (default 50)
--nslots NUM                number of slots (default 2). MMseqs2 cluster parameter
--verbose t|f               reduced verbose (default t)
--verbose_all t|f           complete verbose (default f)

<input directory 1>,<input directory 2>,<input directory 3> comma-separated list of domain diversity analyses generated by run_bgc_dom_div meta (i.e., output directories)
<output directory> name of the output directory

```
Note: the clustering minimum identity is only used for the rarefaction and diversity modeling. The ODU representative sequences placed onto the tree are from the clustering generated with `run_bgc_dom_div.bash meta`. That is, ODUs are composed of sequences from the same sample.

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
`run_bgc_dom_div.bash merge` generates an output directory with the following files:

- **DOMAIN_cluster2abund.tsv**: Clustering output integrating different samples. Columns are cluster name, sample, sequence id, and abundance.  
- **DOMAIN_model_div_est.png**: Shannon diversity estimates plot comparing samples.  
- **DOMAIN_model_div_est.tsv**: Shannon diversity estimate obtained in each iteration. Columns are sample name and diversity estimate.  
- **DOMAIN_rare_div_est.png**: Shannon diversity estimate rarefaction plot.  
- **DOMAIN_rare_div_est.tsv**: Shannon diversity estimates of rarefied samples. Columns are sample name, subsample id, sample size, and Shannon diversity estimate.  
- **DOMAIN_tree_data/DOMAIN_placements_tree.png**: Phylogenetic tree image including the placed domain sequences from all samples.  
- **DOMAIN_tree_data/DOMAIN_query_info.csv**: Phylogenetic placement statistics.  
- **DOMAIN_tree_data/DOMAIN_query.jplace**: Phylogenetic tree including the placed domain sequences from all the samples in jplace format.  
- **DOMAIN_tree_data/DOMAIN_query.newick**: Phylogenetic tree including the placed domain sequences from all the samples in newick format.  
- **DOMAIN_tree_data/DOMAIN/ref_added_query.align.fasta**: Multiple sequence alignment of domains sequences from all samples, against the reference sequences.  

Note: the rarification plot and the phylogenetic placement files (i.e., **DOMAIN_tree_data/\*** files) will not be generated using default parameters.  
Note2: Although the tools generate a series of figures to visualize the analysis, all these figures can be reproduced locally by the users based on the output tables generated: users can adjust and customize these figures if needed.

