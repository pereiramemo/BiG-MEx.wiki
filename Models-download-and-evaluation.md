Here you can download the BGC class abundance models, and check the cross validation (CV) analysis. You can use these models with **run_bgc_class_pred**. Assuming you already created the **counts.tbl** file:
```
./run_bgc_class_pred.bash \
  counts.tbl \
  General_model.RData \
  out_class_pred \
--overwrite t \
--verbose t

```

Note: Since we are using Docker, make sure **counts.tbl** and **General_model.RData** are in the same folder.

#### Environment-specific models:
1) **General**. Reference taxonomy: random sampling from [RefSeq database](https://www.ncbi.nlm.nih.gov/refseq/).  
[Download](https://github.com/pereiramemo/BiG-MEx/wiki/files/General_model.RData) and [(CV)](https://pereiramemo.shinyapps.io/shiny_app_general_cv/).
2) **Marine**. Reference taxonomy: [Ocean Microbial Reference Gene Catalog (OM-RGC)](http://ocean-microbiome.embl.de/companion.html).  
[Download](https://github.com/pereiramemo/BiG-MEx/wiki/files/Marine-RM_model.RData) and [CV](https://pereiramemo.shinyapps.io/shiny_app_oms_cv/).
3) **Human infant gut**. Reference taxonomy: [Sharon et al., 2013](https://ggkbase.berkeley.edu/carrol/organisms).  
[Download](https://github.com/pereiramemo/BiG-MEx/wiki/files/IGD_model.RData) and [CV](https://pereiramemo.shinyapps.io/shiny_app_igd_cv/).
4) **Human gastrointestinal tract**. Reference taxonomy: [HMP](https://hmpdacc.org/) genome sequences.  
[Download](https://github.com/pereiramemo/BiG-MEx/wiki/files/Human-Stool_model.RData) and [CV](https://pereiramemo.shinyapps.io/shiny_app_HMP_GIT_CV/).
5) **Human oral cavity**. Reference taxonomy: HMP genome sequences.  
[Download](https://github.com/pereiramemo/BiG-MEx/wiki/files/Human-Oral_model.RData) and [CV](https://pereiramemo.shinyapps.io/shiny_HMP_Oral_CV/).
6) **Human urogenital tract**. Reference taxonomy: HMP genome sequences.  
[Download](https://github.com/pereiramemo/BiG-MEx/wiki/files/HMP_UGT_model.RData) and [CV](https://pereiramemo.shinyapps.io/shiny_hmp_ugt_cv/).

#### Taxon-specific models:
1) **Streptomyces**. Reference genomes taken from [RefSeq database](https://www.ncbi.nlm.nih.gov/refseq/).  
[Download](https://github.com/pereiramemo/BiG-MEx/wiki/files/Streptomyces_model.RData) and [CV](https://pereiramemo.shinyapps.io/shiny_app_streptomyces_cv/).
