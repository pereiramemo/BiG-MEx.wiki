# Getting started


## 1. Gather data
In this example we will analize four different simulated metagenimc samples of the Ocean Sampling Day campaign 2014: OSD1, 2, 3 and 4.
First, we download the workable merged and un merged sequence data.


```bash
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

```bash
for i in $( echo "${SAMPLES}" ); do

  cat "${OUTPUT_DIR}/OSD${i}_ME_shotgun_workable_merged.fastq.gz" \
  "${OUTPUT_DIR}/OSD${i}_SE_shotgun_workable_merged.fastq.gz" > \
  "${OUTPUT_DIR}/OSD${i}_ME_n_SE_shotgun_workable_merged.fastq.gz"

  rm "${OUTPUT_DIR}/OSD${i}_ME_shotgun_workable_merged.fastq.gz" \
  "${OUTPUT_DIR}/OSD${i}_SE_shotgun_workable_merged.fastq.gz"

done
```

## 2. run domanin annotation: bgc_dom_annot


```bash
for i in $( echo "${SAMPLES}" ); do

  sudo "${BIN}/run_bgc_dom_annot.bash" \
  "${OUTPUT_DIR}/OSD${i}_ME_n_SE_shotgun_workable_merged.fastq.gz" \
  "${OUTPUT_DIR}/out_dom_annot_osd${i}" \
  --intype dna \
  --nslots 2 \
  --sample "osd${i}" \
  --verbose t

  echo "sample osd${i}"
  
done
```

## 3. run dviersity analysis: bgc_dom_div

Given that we are using Docker, all input files must be in the same directory.

```bash
for i in $( echo "${SAMPLES}" ); do

  sudo mv "${OUTPUT_DIR}/out_dom_annot_osd${i}"/se_bgc_dom.gz \
  "${OUTPUT_DIR}/se_bgc_dom_osd${i}".gz
  
done
  
```

Now we can run bgc_dom_div in sample mode.
```bash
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
  --nslots 4 \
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

```bash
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
```bash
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
