To train a BGC class abundance model we use simulated metagenomic data. This allows us to estimate with relative precision the BGC class abundance, and "learn" how these relate to the BGC domain abundances, estimated from the annotation of unassembled metagenomic data. Each model is trained by using the BGC class abundance as the response variable and its domain abundances as predictor variables.

Here, we provide the code to generate the BGC class and domain abundances based on simulated metagenomic data, and train the BGC class abundance models. By simulating metagenomes with the appropriate taxonomic profiles, users can customize the models for the mining of BGC classes in any type environment.

* [**Here**](https://github.com/pereiramemo/BiG-MEx/wiki/Data-simulation) there is a workflow to generate the simulated the BGC domain and class abundances.

* [**Here**](https://rawgit.com/pereiramemo/BiG-MEx/master/machine_leaRning/bgcpred_workflow.html) there is a step-by-step tutorial of how to train your models with [**bgcpred**](https://github.com/pereiramemo/bgcpred).

