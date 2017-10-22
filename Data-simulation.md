Table of contents
=================

  1. [Introduction](#introduction)
  2. [Requirements](#requirements)
  3. [Prepare-folders](#Prepare-folders)
  4. [Downloading-complete-genomes](#Downloading-complete-genomes)
  5. [BGC-class-annotation](#BGC-class-annotation)
  6. [Metagenome-simualtion](#Metagenome-simualtion)
  7. [BGC-domain-annotation](#BGC-domain-annotation)


## 1. Introduction
In this workflow we will generate the BGC class and domain abundance tables
used to create the BGC class relative counts (RCs) models used in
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


## 3. Prepare environment

We will create five folders where we will store the data preprocessing intermediate steps and final results.
```
# make folders
mkdir -p data_simulation/tables
mkdir data_simulation/abundance_tables
mkdir data_simulation/metagenomes
mkdir data_simulation/metagenomes_annot
mkdir data_simulation/ref_genomes
mkdir data_simulation/ref_genomes_annot
mkdir data_simulation/ref_genomes_coverage

# define tools variables
NSLOTS="8"
run_antismash="/home/epereira/bin/run_antismash"
r_interpreter="/bioinf/home/epereira/bin/R-3.4.1/bin/R"
metasim="/bioinf/home/epereira/bin/MetaSim"
reformat="/bioinf/software/bbmap/bbmap-35.14/reformat.sh"
vsearch="/bioinf/software/vsearch/vsearch-2.4.2/bin/vsearch"
fraggenescan="/bioinf/software/fraggenescan/fraggenescan-1.19/\
run_FragGeneScan.pl"
run_bgc_dom_annot="/bioinf/projects/megx/domain2class_predictions/\
diversity_estimates/phylogenetic_pipeline/analysis/scripts/bgc_dom_annot/\
bgc_dom_annot.bash"
bwa="/bioinf/software/bwa/bwa-0.7.12/bwa"
genomecoveragebed="/bioinf/software/bedtools/bedtools-2.23.0/\
bin/genomeCoverageBed"
samtools_version="1.5"
samtools="/bioinf/home/epereira/bin/samtools-1.5/samtools"
picard="/bioinf/software/picard/picard-1.133/picard.jar"

```


## 3. Downloading-complete-genomes
We will follow an approach similar to
[link](https://www.ncbi.nlm.nih.gov/genome/doc/ftpfaq/#allcomplete)

First we download the [OM-RGC taxonomy table](files/OM_reference_genomes_proka.csv) and the
[assembly_summary.txt](ftp://ftp.ncbi.nlm.nih.gov/genomes/refseq/bacteria/assembly_summary.txt) table from NCBI and store these in the tables folder.

```
wget --directory-prefix=tables \
https://github.com/pereiramemo/ufBGCtoolbox/wiki/files/OM_reference_genomes_proka.csv
wget --directory-prefix=tables \
ftp://ftp.ncbi.nlm.nih.gov/genomes/refseq/bacteria/assembly_summary.txt

```

We parse the assembly_summary.txt table to extract the URLs of the OMRGC complete genomes using awk and egrep. Then we download the genomes with wget.

```

ASSEM_SUMM="tables/assembly_summary.txt"
ASSEM_SUMM_REDU="tables/assembly_summary_redu.txt"
TAXA_QUERIES="tables/OM_reference_genomes_proka.csv"
TAXA_QUERIES_NAMES="tables/OM_reference_genomes_proka_names.csv"
URLS="tables/OM_reference_genomes_proka_urls.csv"

# format assembly_summary.txt table
awk 'BEGIN {FS="\t"; OFS="\t" } {
  if ( $12=="Complete Genome" && $11=="latest" ) {
    file = $20
    sub(".*/","",file)
    print $8,$20"/"file"_genomic.fna.gz";
  }
}' "${ASSEM_SUMM}" > "${ASSEM_SUMM_REDU}"


# format OM_reference_genomes_proka.csv table
awk 'BEGIN {FS="\t" } {
  if ( NR > 1 ) {
    print $8
  }
}' "${TAXA_QUERIES}" > "${TAXA_QUERIES_NAMES}"

# extract urls
egrep -w -f "${TAXA_QUERIES_NAMES}" "${ASSEM_SUMM_REDU}" | \
cut -f2 > "${URLS}"

# downlaod the data.
wget \
--tries=2 \
--directory-prefix=ref_genomes \
--timeout=120 \
-i "${URLS}"

```

## 4. BGC-class-annotation

To annotate the complete genomes we will use antiSMASH and store the output in the ref_genomes_annot folder.

```
# first, we uncompress the genome data
gunzip ref_genomes/*.gz

# and then run antiSMASH
GENOMES=$(ls ref_genomes/*.fna )

for FNA in $(echo "${GENOMES}"); do

  "${run_antismash}" \
  "${FNA}" \
  ref_genomes_annot \
  --cpus "${NSLOTS}" \
  --input-type nucl \
  --genefinding prodigal

done

```

## Metagenome-simualtion

We will use metaSIM to simulate the metagenomes (CITA). Although, there are several other tools that can be used (e.g. GemSim, ...) we found metSIM more reliable, faster, easy to use and easy to install than others tested. The first thing we have to do, is to create an abundance profile for each simulateded metagenome.

```

REF_GENOMES_LIST="tables/ref_genome2headers.list"
egrep ">" ref_genomes/*.fna | \
sed "s/^ref_genomes\/\(.*.fna\):>\(.*$\)/\1\t\2/" > "${REF_GENOMES_LIST}"

"${r_interpreter}" --vanilla --slave <<RSCRIPT

library("dplyr")

GENOME2HEADER <- read.csv("${REF_GENOMES_LIST}", header = F, sep = "\t", stringsAsFactors = F )
colnames(GENOME2HEADER) <- c("genomes","header")
GENOMES <- unique(GENOME2HEADER[,1])

TABLE <- list()
for ( i in c(1:20) ) {

  set.seed(i)
  RICH <- sample(x = 20:30, size = 1, replace = F)

  set.seed(i)
  GENOME_SUBSAMP_i <- sample(x = 1:length(GENOMES), size = RICH, replace = F)
  GENOME_SUBSAMP <- GENOMES[GENOME_SUBSAMP_i]

  set.seed(i)
  ABUND <- rlnorm(n = RICH , meanlog = 1, sdlog = 0.5 )
  ABUND <- ABUND/sum(ABUND)

  GENOME2ABUND <- data.frame(genomes = GENOME_SUBSAMP, abund = ABUND, stringsAsFactors = F)
  GENOME2HEADER2ABUND <- left_join(GENOME2ABUND, GENOME2HEADER, by = "genomes")

  HEADER2ABUND <- GENOME2HEADER2ABUND %>%
  group_by(genomes) %>%
  mutate( abund2 = (abund/length(genomes)*1000000 ) %>% round() ) %>%
  ungroup() %>%
  cbind(name = "name") %>%
  select(abund2,name,header)

  f <- paste( "abundance_tables/sim_meta_igd-", i, ".mprf", sep = "")
  write.table(file = f,x = HEADER2ABUND, quote = T, sep = "\t", row.names = F,
              col.names = F)

}

RSCRIPT

# a formatting detail
sed -i "s/\"name\"/name/"  abundance_tables/*.mprf

```

Once we have the abundance profiles, we can have to load the reference genomes in the metaSIM database.
Here you can downlaod the [error_model.mcon](files/error_model.mconf) and [insert_size.txt](files/insert_size.txt) tables.
```

PROFILES=$(ls abundance_tables/*.mprf )
ERROR_MODEL="tables/error_model.mconf"
INSERT_SIZE="tables/insert_size.txt"

"${metasim}" cmd --add-files ref_genomes/*.fna

echo "${PROFILES}" | head -10 | \
while read P; do

  "${metasim}" cmd \
    --empirical \
    --empirical-cfg "${ERROR_MODEL}" \
    --empirical-clones "${INSERT_SIZE}" \
    --reads 200000 \
    --threads "${NSLOTS}" \
    --empirical-pe-probability 1 \
    --output-dir metagenomes \
    "${P}";

done

```
Although metaSIM was quite convenient, we will have to add the quality values.
```
# compute quality scores from error probabilities
QUAL_SCORE=$( awk 'NR > 2 { Q = -10*(log($1)/log(10));
                   printf("%.0f%s", Q," ")} \
              END { printf "\n" }' "${ERROR_MODEL}" )



echo "${PROFILES}" | head -10 | \
while read P; do

  PREFIX=metagenomes/$( basename "${P}" .mprf );

  # linearize fasta
  awk 'NR==1 {print ; next} \
  {printf /^>/ ? "\n"$0"\n" : $1} \
  END {printf "\n"}' "${PREFIX}-Empirical.fna" >  "${PREFIX}_interleaved.fna"

  # creat .qual file
  awk -v Q="${QUAL_SCORE}" \
  '$1 ~ />/ { printf "%s\n%s\n", $0,Q } ' \
  "${PREFIX}_interleaved.fna" > "${PREFIX}.qual"

  # add quality scores
  "${reformat}" \
  in="${PREFIX}_interleaved.fna" \
  int=t \
  overwrite=t \
  qfin="${PREFIX}.qual" \
  out="${PREFIX}.fq"

  # clean
#  rm "${PREFIX}_interleaved.fna" \
#      "${PREFIX}-Empirical.fna" \
#      "${PREFIX}.qual"
done

```

Once we have the fastq files, we split them into R1 and R2 and merge these two.

```

echo "${PROFILES}" | head -10 | \
while read P; do

  PREFIX=metagenomes/$( basename "${P}" .mprf );

  # split into R1 and R2
  cat "${PREFIX}.fq" | paste - - - - - - - - | \
  tee >(cut -f 1-4 | tr "\t" "\n" > "${PREFIX}_R1.fq" ) | \
  cut -f 5-8 | sed "s/^\(@r[0-9]\+\)\.2/\1.1/" | tr "\t" "\n" > \
  "${PREFIX}_R2.fq"

  # merge 
  "${vsearch}" \
  --threads "${NSLOTS}" \
  --fastq_mergepairs "${PREFIX}_R1.fq"  \
  --reverse "${PREFIX}_R2.fq"  \
  --fastaout "${PREFIX}_merged.fasta" \
  --fastaout_notmerged_fwd "${PREFIX}_not_merged_R1.fasta" \
  --fastaout_notmerged_rev "${PREFIX}_not_merged_R2.fasta"

  # concat
  cat "${PREFIX}_merged.fasta" \
      "${PREFIX}_not_merged_R1.fasta" \
      "${PREFIX}_not_merged_R2.fasta" > "${PREFIX}_workable.fasta"

  # clean
#  rm "${PREFIX}.fq" \
#     "${PREFIX}_merged.fasta" \
#     "${PREFIX}_not_merged_R1.fasta" \
#     "${PREFIX}_not_merged_R2.fasta" 

done

```

## BGC domain annotation

For this task, we will run fraggenescan to predict the Open Reading Frames (ORFs) and then run_bgc_dom_annt, to annotate the domains.

```
echo "${PROFILES}" | head -10 | \
while read P; do

  PREFIX=metagenomes/$( basename "${P}" .mprf );
  OUT_PREFIX=metagenomes_annot/$( basename "${P}" .mprf );
  SAMPLE=$( basename "${PREFIX}" )
  
  "${fraggenescan}" \
  -genome="${PREFIX}_workable.fasta" \
  -out="${PREFIX}" \
  -complete=0 \
  -train=illumina_5 \
  -thread=64

  "${run_bgc_dom_annot}" \
  --single_reads "${PREFIX}.faa" \
  --intype prot \
  --verbose t \
  --overwrite t \
  --outdir "${OUT_PREFIX}" \
  --sample "${SAMPLE}" \
  --nslots "${NSLOTS}"

done

```
Once we annotated the domains, we concat the output tables to create a long format annotation table.

```
cat metagenomes_annot/*/counts.tbl > metagenomes_annot/metagenomes_dom_annot.tsv

```
## 5. BGC class coverage estimation

Fist we will remove all genomes for which there was no BGC found.

```
mkdir ref_genomes_annot/no_bgc_found

ls -d ref_genomes_annot/*_genomic | \
while read LINE; do

  BGC001=$( ls "${LINE}"/*.cluster001.gbk )

  if [[ ! -f "${BGC001}" ]]; then
    mv "${LINE}" ref_genomes_annot/no_bgc_found
  fi

done

```
Create the annotation table. This will make easer down stream analysis.

```
ls -d ref_genomes_annot/*_genomic/ | \
while read LINE; do

  awk -v D="${LINE}" 'BEGIN {FS="\t"} {
    if (NR  == 1 ) {
      NAME=D$1".cluster";
    }
    printf "%s%03d%s\t%s\n",  NAME,NR,".gbk",$3
  }' "${LINE}/geneclusters.txt"

done > ref_genomes_annot/cluster2bgc_class.tsv

```

Convert gbk to fasta

```

cat ref_genomes_annot/cluster2bgc_class.tsv | \
while read LINE; do

  CLUSTER_GBK=$( echo "${LINE}" | cut  -f1 )
  BGC_CLASS=$( echo "${LINE}" | cut -f2 )
  CLUSTER_FASTA=$( echo "${CLUSTER_GBK}" | sed "s/.gbk$//" )"_${BGC_CLASS}.fasta"

  # convert to fasta
  seqret -sequence "${CLUSTER_GBK}" -outseq "${CLUSTER_FASTA}"

  sed -i "s/^>/>${BGC_CLASS}-/" "${CLUSTER_FASTA}"

done

```

### map metagenomes to BGCs

First we will have to index all BGC fasta sequences and create a folder for each metagenome where we have all the BGG sequences from all the genomes that make up its community profile.

```

# index fasta

ls -d ref_genomes_annot/*_genomic | \
while read LINE; do
  cat "${LINE}"/*cluster*.fasta > "${LINE}/all_bgc.fasta"
  "${bwa}" index "${LINE}/all_bgc.fasta"
done

REF_GENOMES_LIST="tables/ref_genome2headers.list"
PROFILES=$(ls abundance_tables/*.mprf )


# create community genomes list

echo "${PROFILES}" | head -5 | \
while read LINE; do

  PREFIX=ref_genomes_coverage/$( basename "${LINE}" .mprf );
  mkdir "${PREFIX}"

  awk 'BEGIN { FS="\t" } {
    if ( NR == FNR ) {
      array_header2genome[$2]=$1
      next;
    }
   HEADER=$3
   gsub("\"","",HEADER)
   print array_header2genome[HEADER]
  }' "${REF_GENOMES_LIST}" "${LINE}" | sort | uniq > "${PREFIX}/community_genomes.list"

done


# map reads

echo "${PROFILES}" | head -1 | \
while read P; do

  PREFIX=ref_genomes_coverage/$( basename "${P}" .mprf );
  SAMPLE=$( basename "${P}" .mprf );
  R1=metagenomes/"${SAMPLE}_R1.fq"
  R2=metagenomes/"${SAMPLE}_R2.fq"

  # concat all community ref BGCs
  cat "${PREFIX}"/community_genomes.list | \
  while read G; do
    cat ref_genomes_annot/"${G/.fna/}"/all_bgc.fasta >> \
        "${PREFIX}/tmp.fasta"
  done

  awk ' $1 ~ />/ { sub(">","",$0); n++; print ">"n"-"$0; next }; { print $0 }' \
  "${PREFIX}/tmp.fasta" > "${PREFIX}/all_bgc_ref.fasta"

  # index
  "${bwa}" index "${PREFIX}/all_bgc_ref.fasta"

   # map
  "${bwa}" mem \
  -M \
  -t "${NSLOTS}" \
  "${PREFIX}/all_bgc_ref.fasta" "${R1}" "${R2}" > \
  "${PREFIX}/${SAMPLE}.sam"

done


  # convert to bam
  "${samtools}" view -@ "${NSLOTS}" -q 20 -F 4 -b \
  "${PREFIX}/${SAMPLE}".sam > "${PREFIX}/${SAMPLE}.bam"

  # sort 
  "${samtools}" sort  -@ "${NSLOTS}" \
  "${PREFIX}/${SAMPLE}.bam" > "${PREFIX}/${SAMPLE}.sorted.bam"

  # clean
    rm "${PREFIX}/${SAMPLE}.sam"
    rm "${PREFIX}/tmp.fasta"

  # remove duplicates
  java -jar "${picard}" MarkDuplicates \
        INPUT="${PREFIX}/${SAMPLE}".sorted.bam \
        OUTPUT="${PREFIX}/${SAMPLE}".sorted.markdup.bam \
        METRICS_FILE="${PREFIX}/${SAMPLE}".sorted.markdup.metrics.txt \
        REMOVE_DUPLICATES=TRUE \
        ASSUME_SORTED=TRUE \
        MAX_FILE_HANDLES_FOR_READ_ENDS_MAP=900

done

################
compute coverage
################

"${genomecoveragebed}" -d \
-ibam "${SAM_FILE_NAME}".sorted.markdup.bam \
-g  "${FGS_ORFS}"_subseqs.ffn > "${SAM_FILE_NAME}"-coverage.list

awk  '{ if ( Gp==$1 ) {
      Gp=$1;
      tot = $3 + tot;
      n = n + 1;

      if ($3!=0) {
        C = C + 1
        }

      } else {

      if (NR >=2 ) {
        mean= tot/n ;
        breadth=C/n;
        print Gp, mean, breadth, n ,C;
        tot="";
        mean="";
        breadth="";
        n="";
        C="";
        Gp=$1;
        }

        if (NR == 1 ) {
          Gp=$1;
          tot = $3 + tot;
          n = n + 1;
          if ($3!=0) { C = C + 1 }
        }
      }
    } END {
           mean= tot/n ;
           breadth=C/n;
           print Gp, mean, breadth, n ,C
           };' \
"${SAM_FILE_NAME}"-coverage.list > "${SAM_FILE_NAME}"-coverage.table

