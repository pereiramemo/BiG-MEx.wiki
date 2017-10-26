To train a BGC class relative counts (RCs) model we use simulated metagenomic data. This allows us to "learn" the patterns in the relationship between the RCs of a BGC class and its domains. Each model is trained by using the domain RCs as predictor variables and the BGC class RCs as response variables.

Although we only provide BGC class RC models designed for the mining of BGCs in marine environments, we will be uploading models to screen metagenomes from other types of environments in the near future. Additionally, we provide the code so that users can simulate their own metagenomic data, and train the BGC class RC models. By defining the appropriate taxonomic profile, any user can customize the models for the mining of BGC classes in any type environment.

[**Here**](https://github.com/pereiramemo/ufBGCtoolbox/wiki/Data-simulation), we show a workflow that you can use to generate the simulated the BGC domain and class abundances.

And [**here**](https://rawgit.com/pereiramemo/ufBGCtoolbox/master/machine_leaRning/bgcpred_workflow.html) there is a step-by-step tutorial of how to train your models with [**bgcpred**](https://github.com/pereiramemo/bgcpred).


