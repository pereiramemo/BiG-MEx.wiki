To train a BGC class relative counts (RCs) model we use simulated metagenomic data. This allows us to estimate with relative precision the BGC class RCs, and "learn" how these relate to the BGC domain RCs, estimated from the annotation of unassembled metagenomic data. Each model is trained by using the BGC class RCs as the response variable and its domain RCs as predictor variables.

Although, we currently only provide BGC class RCs models designed for the mining of marine environments, we will be uploading models to screen metagenomes from other types of environments in the near future. We provide, however, the code to generate the BGC class and domain abundances based on simulated metagenomic data, and train the BGC class RCs models. By simulating metagenomes with the appropriate taxonomic profiles, users can customize the models for the mining of BGC classes in any type environment.

* [**Here**](https://github.com/pereiramemo/ufBGCtoolbox/wiki/Data-simulation) there is a workflow to generate the simulated the BGC domain and class abundances.

* [**Here**](https://rawgit.com/pereiramemo/ufBGCtoolbox/master/machine_leaRning/bgcpred_workflow.html) there is a step-by-step tutorial of how to train your models with [**bgcpred**](https://github.com/pereiramemo/bgcpred).

#### Current models:
1) General models: [Download](https://github.com/pereiramemo/ufBGCtoolbox/wiki/files/General_model.RData) and [evaluation](https://rawgit.com/pereiramemo/ufBGCtoolbox/master/machine_leaRning/BGC_class_RC_models_General_CV.html)
2) Ocean models (OMRGC + TARA MAGs): [Download](https://github.com/pereiramemo/ufBGCtoolbox/wiki/files/OMs_model.RData) and [evaluation](https://rawgit.com/pereiramemo/ufBGCtoolbox/master/machine_leaRning/BGC_class_RC_models_OMs_CV.htm)
3) Infunt gut microbiome models (IGD): [Download](https://github.com/pereiramemo/ufBGCtoolbox/wiki/) and [evaluation](https://github.com/pereiramemo/ufBGCtoolbox/wiki/)

Note: You can use any of these models with run_bgc_class_pred with a command like the following (assuming you already created the out_dom_annot/counts.tbl file):
```
./run_bgc_class_pred.bash \
out_dom_annot/counts.tbl \
General_model.RData out_class_pred \
--overwrite t \
--verbose t

```
