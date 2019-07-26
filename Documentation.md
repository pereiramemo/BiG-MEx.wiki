The run_bgc_\*.bash scripts included in BiG-MEx run docker images, which include all the code, dependencies and data used in the analyses. Given that we are using [docker](https://www.docker.com/), if your user is not in the [docker group](https://docs.docker.com/engine/installation/linux/linux-postinstall/#manage-docker-as-a-non-root-user) in Linux or Mac OS, the run_bgc_\*.bash scripts have to be executed with sudo.

Note: Expected running times for processing a one million reads metagenome in a desktop computer using two threads:  
run_bgc_dom_annot.bash: ~5 minutes  
run_bgc_dom_div.bash sample: ~1.5 minutes per domain  
run_bgc_class_pred.bash: ~5 seconds  

### 1. bgc_dom_annot
This first module runs [UProC](http://uproc.gobics.de/) using a BGC domain database. It takes as an input metagenomic unassembled data and outputs a BGC domain abundance profile table.

#### See help
```
./run_bgc_dom_annot.bash . . --help

Usage: run_bgc_dom_annot.bash <R1> <R2> <SR> <output directory> <options>
  
  [-h|--help] [-i|--intpye CHAR] [-s|--sample CHAR] [-t|--nslots INT]
  [-s|--verbose t|f] [-w|--overwrite t|f]

-h, --help      print this help
-i, --intype    type of input data (i.e. prot or dna)
-s, --sample    sample name (default "metagenomeX")
-t, --nslots    number of slots (default 2). UProC parameter
-v, --verbose   t or f, run verbosely (default f)
-w, --overwrite t or f, overwrite current directory (default f)

```

#### Example

```
./run_bgc_dom_annot.bash \
metagenome_sampleX_R1.fasta.gz \
metagenome_sampleX_R2.fasta.gz \
out_dom_annot \
--intype dna \
--nslots 2 \
--overwrite t
--verbose t
```

#### Output
The files are found in `out_dom_annot` folder:

- **class2domains2abund.tbl**: Annotation counts table. Columns are sample name, BGC class, domain, and domain abundance.  
- **counts.tbl**: Annotation counts table. Columns are sample name, domain, and domain abundance.  
- **pe_bgc_dom.gz**: [UProC](http://uproc.gobics.de/) domain annotation output.  
- **seqs.blout**: BLASTN output in tabular format [(-outfmt 6)](https://www.ncbi.nlm.nih.gov/books/NBK279684/#appendices.Options).

### 2. bgc_dom_div  

The **bgc_dom_div** has three different modes: amplicon, metagenome and merge.  
- **Amplicon mode (amp)**: it takes as an input an amplicon sample of one domain, it clusters the domain sequences, computes the Shannon diversity index, and places the sequences on pre-computed reference trees.  
- **Metagenome mode (meta)**: it takes as an input metagenomic unassembled data and generates a targeted assembly of the domains. Subsequently, it clusters the assembled sequences, computes the Shannon diversity index, and places the sequences on pre-computed reference trees.  
- **Merge mode**: it integrates the amplicon or metagenome mode results obtained for different samples to compute the diversity based on rarefied subsamples and performs the phylogenetic placement.  

#### See help: amplicon sample mode

```
./run_bgc_dom_div.bash amp . . . --help

Usage: run_bgc_dom_div.bash amp <R> <output directory> <options>
  
  [-h|--help] [-b|--blast t|f] [-d|--domain CHAR] [-f|--font_size NUM] 
  [-fts|--font_tree_size NUM] [-id|--identity NUM] [-n|--num_iter NUM] 
  [-or|--only_rep t|f] [-p|--plot_tree t|f] [-ph|--plot_height NUM] 
  [-pw|--plot_width NUM] [-pth|--plot_tree_height NUM] 
  [-ptw|--plot_tree_width NUM] [-t|--nslots NUM] [-v|--verbose t|f]   
  [-w|--overwrite t|f]

-h, --help  print this help
-b, --blast t or f, run blast against reference database (default f) 
-d, --domain    target domain name
-f, --font_size violin plot font size (default 3). R parameter
-fts,   --font_tree_size    tree plot font size (default 1). R parameter
-id,    --identity  clustering minimum identity (default 0.7). mmseqs cluster parameter
-n, --num_iter  number of iterations to estimate diversity distribution (default 100)
-or,    --only_rep  t or f, place only representative cluster domain sequences onto reference tree (default t)
-p, --plot_tree t or f, place sequences onto reference tree and generate plot
-ph,    --plot_height   violin plot height (default 3). R parameter
-pw,    --plot_width    violin plot width (default 3). R parameter
-pth,   --plot_tree_height  tree plot height (default 12). R parameter
-ptw,   --plot_tree_width   tree plot width (default 14). R parameter
-t, --nslots    number of slots (default 2). FragGeneScan, and mmseqs cluster
-v, --verbose   t or f, run verbosely (default f)
-w, --overwrite t or f, overwrite current directory (default f)

<R> is the read file (fasta of fastq) with the amplicon sequences
<output directory> is the directory name to be used

```
#### Example

```
./run_bgc_dom_div.bash amp \
amplicon_sampleX_R1.fasta.gz \
amplicon_sampleX_R2.fasta.gz \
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

- **PKS_KS_cluster2abund.tsv**: Clustering output. Columns are cluster name, 
sequence id and coverage.  
- **PKS_KS_div_est.tsv**: Shannon diversity estimate for each iteration. 
Columns 
are domain name and diversity estimate.  
- **PKS_KS_div_est.pdf**: Shannon diversity estimate violin plot.  
- **PKS_KS_dom_seqs.blout**: BLASTN output in tabular format [(-outfmt 
6)](https://www.ncbi.nlm.nih.gov/books/NBK279684).  
- **PKS_KS_dom_seqs.faa**: Domain amino acid sequences identified in the 
assembled data.  
- **PKS_KS_summary_model_div_est.tsv**: Diversity estimate, and diversity 
estimate mean and standard deviation.  
- **PKS_KS_tree_data/PKS_KS_placements_tree.pdf**: Phylogenetic tree image 
including the placed domain sequences.  
- **PKS_KS_tree_data/PKS_KS_query_info.csv**: Phylogenetic placement 
statistics.  
- **PKS_KS_tree_data/PKS_KS_query.jplace**: Phylogenetic tree including the 
placed domain sequences in jplace format.  
- **PKS_KS_tree_data/PKS_KS_query.newick**: Phylogenetic tree including the 
placed domain sequences in newick format.  
- **PKS_KS_tree_data/ref_added_query.align.fasta**: Multiple sequence 
alignement of domain sequences against the reference sequences.  

Note: the BGC reference domain sequences have the following format:  
**[ACC]-[COUNT]-[PROD]-[ABUND]**  
where ACC is the BGC MIBiG accession, COUNT is the domain annotation count 
within the BGC sequence, PROD is the main product name, and ABUND is the 
abundance of the domain after clustering.

#### See help: metagenomic sample mode
```
./run_bgc_dom_div.bash meta . . . --help

Usage: run_bgc_dom_div.bash meta <input file> <R1> <R2> <SR> <output directory> <options>
  
  [-h|--help] [-b|--blast t|f] [-c|--coverage t|f] [-d|--domains CHAR] 
  [-f|--font_size NUM] [-fts|--font_tree_size NUM] [-id|--identity NUM] 
  [-n|--num_iter NUM] [-oa|--output_assembly t|f] [-or|--only_rep t|f] 
  [-p|--plot_tree t|f]  [-ph|--plot_height NUM] [-pw|--plot_width NUM] 
  [-pth|--plot_tree_height NUM] [-ptw|--plot_tree_width NUM] [-t|--nslots NUM] 
  [-v|--verbose t|f] [-w|--overwrite t|f]

-h, --help  print this help
-b, --blast t or f, run blast against reference database (default f)
-c, --coverage  t or f, use coverage to compute diversity (default f) 
-d, --domains   target domain names: comma-separated list
-f, --font_size violin plot font size (default 3). R parameter
-fts,   --font_tree_size    tree plot font size (default 1). R parameter
-id,    --identity  clustering minimum identity (default 0.7). mmseqs cluster parameter
-n, --num_iter  number of iterations to estimate diversity distribution (default 100)
-oa,    --output_assembly   t or f, keep all assembly output files (default f)
-or,    --only_rep  t or f, place only representative cluster domain sequences onto reference tree (default t)
-p, --plot_tree t or f, place sequences onto reference tree and generate plot
-ph,    --plot_height   violin plot height (default 3). R parameter
-pw,    --plot_width    violin plot width (default 3). R parameter
-pth,   --plot_tree_height  tree plot height (default 12). R parameter
-ptw,   --plot_tree_width   tree plot width (default 14). R parameter
-t, --nslots    number of slots (default 2). metaSPAdes, FragGeneScan, hmmsearch, mmseqs cluster, bwa mem, and samtools parameter  
-v, --verbose   t or f, run verbosely (default f)
-w, --overwrite t or f, overwrite current directory (default f)

<input file> is the BGC domain annotation file generated by bgc_dom_annot (i.e,. *_bgc_dom.gz)
<R1>, <R2>, and <SR> are the read files (fasta of fastq) used to annotate the BGC domains with bgc_dom_annot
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

- **PKS_AT_cluster2abund.tsv**: Clustering output. Columns are cluster name, sequence id and coverage.  
- **PKS_AT_div_est.tsv**: Shannon diversity estimate for each iteration. Columns are domain name and diversity estimate.  
- **PKS_AT_div_est.pdf**: Shannon diversity estimate violin plot.  
- **PKS_AT_dom_seqs.blout**: BLASTN output in tabular format [(-outfmt 
6)](https://www.ncbi.nlm.nih.gov/books/NBK279684/#appendices.
Options_for_the_commandline_a).  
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

  [-h|--help] [-d|--domain CHAR] [-fs|--font_size NUM] 
  [-fts|--font_tree_size NUM] [-id|--identity NUM] [-n|--num_iter NUM] 
  [-or|--only_rep t|f] [-pr|--plot_rare_curve t|f] [-ph|--plot_height NUM]
  [-pw|--plot_width NUM] [-pt|--plot_tree t|f] [-pth|--plot_tree_height NUM] 
  [-ptw|--plot_tree_width NUM] [-s|--sample_increment INT] [-t|--nslots INT]
  [-v|--verbose t|f] [-w|--overwrite t|f]

-h, --help  print this help
-d, --domain    domain name
-fs,    --font_size plot font size in rarefaction plot (default 10). R parameter
-fts,   --font_tree_size    plot font size in tree plot (default 2). R parameter
-id,    --identity  clustering minimum identity (default 0.7). mmseqs cluster parameter 
-n, --num_iter  number of iterations in each random subsampling (default 100)
-or,    --only_rep  t or f, place only representative cluster domain sequences onto reference tree (default t)
-pr,    --plot_rare_curve   t or f, make rare curve plot (default f)
-ph,    --plot_height   plot height (default 4). R parameter
-pw,    --plot_width    plot width (default 8). R parameter
-pt,    --plot_tree t or f, place sequences onto reference tree and generate plot (default f)
-pth,   --plot_tree_height  tree plot height (default 12). R parameter
-ptw,   --plot_tree_width   tree plot width (default 14). R parameter
-s, --sample_increment  increment in rarefaction (default 50)
-t, --nslots    number of slots (default 2). mmseqs cluster parameter
-v, --verbose   t or f, run verbosely (default f)
-w, --overwrite t or f, overwrite current directory (default f)

<input directory 1>,<input directory 2>,<input directory 3> is a comma-separated list of output directories generated by bgc_dom_div using the amp or meta modes
<output directory> is the directory name to be used

```
Note: the clustering minimum identity is only used for the rarefaction and diversity modeling. The representative sequences placed in the tree, are obtained from the `run_bgc_dom_div.bash amp` or `run_bgc_dom_div.bash meta` clustering. This way all ODUs are composed of sequences from the same sample.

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
The files are found in `out_dom_merged_div_BGCdomainName` folder:

- **out_dom_merged_div_PKS_AT/PKS_AT_cluster2abund.tsv**: Integrated clustering output. Columns are cluster name, sample, sequence id and coverage.  
- **out_dom_merged_div_PKS_AT/PKS_AT_model_div_est.pdf**: Shannon diversity estimates plot.  
- **out_dom_merged_div_PKS_AT/PKS_AT_model_div_est.tsv**: Shannon diversity estimate for each iteration. Columns are sample name and diversity estimate.  
- **out_dom_merged_div_PKS_AT/PKS_AT_rare_div_est.pdf**: Shannon diversity estimate rarefaction plot.  
- **out_dom_merged_div_PKS_AT/PKS_AT_rare_div_est.tsv**: Shannon diversity estimates in rarefaction. Columns are sample name, subsample id, sample size, and Shannon diversity estimate.  
- **out_dom_merged_div_PKS_AT/PKS_AT_tree_data/PKS_AT_placements_tree.pdf**: Phylogenetic tree image including the placed domain sequences from all samples.  
- **out_dom_merged_div_PKS_AT/PKS_AT_tree_data/PKS_AT_query_info.csv**: Phylogenetic placement statistics.  
- **out_dom_merged_div_PKS_AT/PKS_AT_tree_data/PKS_AT_query.jplace**: Phylogenetic tree including the placed domain sequences from all the samples in jplace format.  
- **out_dom_merged_div_PKS_AT/PKS_AT_tree_data/PKS_AT_query.newick**: Phylogenetic tree including the placed domain sequences from all the samples in newick format.  
- **out_dom_merged_div_PKS_AT/PKS_AT_tree_data/PKS_AT/ref_added_query.align.fasta**: Multiple sequence alignment of domains sequences from all samples, against the reference sequences.  

### 3. bgc_class_pred
This module is based on the [bgcpred](https://github.com/pereiramemo/bgcpred) R package, which includes a library of BGC class abundance models. Based on the domain profile generated by bgc_dom_annot, this module computes the BGC class abundance profile.

#### See help
```
./run_bgc_class_pred.bash . . --help

Usage: run_bgc_class_pred.bash <input file> <input models> <output directory> <options>
  
  [-h|--help] [-nc|--no-convert t|f] [-v|--verbose t|f] [-w|--overwrite t|f]
 
-h, --help      print this help
-c,--convert2relative  t or f, convert prfile to relative counts (default f)
-v,--verbose    t or f, run verbosely (default f)
-w, --overwrite t or f, overwrite current directory (default f)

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

- **out_class_pred/bgc_class_pred.pdf**: Prediction output. BGC class abundance barplot.  
- **out_class_pred/bgc_class_pred.tsv**: Prediction output. BGC class abundance table.  

