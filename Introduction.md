### Introduction

The secondary metabolism (SM) of microorganisms comprises a large diversity of functions and compounds that play an important role in their ecology and physiology. In addition, SM produces a variety of products that are highly valuable
for industrial and medical applications. The genes involved in these metabolic pathways are commonly organized in Biosynthetic Gene Clusters (BGCs): physically clustered genes that encode the biosynthetic enzymes of a pathway (Fischbach & Voigt, 2010).

Although, the identification of BGCs in sequenced genomes has been an active area of research (e.g. Cimermancic et al., 2014; Weber et al., 2015; Blin et al., 2016) there is a huge reservoir of microbial functional diversity in the environment that is not represented in sequenced genome databases (Wilson & Piel, 2013). Metagenomics offers a unique opportunity to mine microbial taxa from a wide range of environments for novel BGCs (Medema & Fischbach, 2015). However, our ability to exploit this data is hindered by computational limitations. Mainly, this derives from the complexity and high volume of metagenomic data, and the fact that current sequencing technologies produce sequence reads orders of magnitude shorter in length compared to full-length BGC nucleotide sequences (Wilson & Piel, 2013). 

The assembly and subsequent annotation of BGC sequences in current metagenomic datasets can take several weeks of
computation on high-performance computer servers. Although there are several bioinformatic tools available for natural product research (Weber & Kim, 2016), there is a need to improve the efficiency of genome mining tools for analyzing big volumes of data. 

To overcome this limitation, we developed the ultra-fast BGC toolbox (ufBGCtoolbox) for the mining of BGC domains and classes in unassembled metagenomic data. ufBGCtoolbox consists of three modules: 1) fast identification of BGC protein domains; 2) BGC domain-specific diversity estimation; 3) BGC class relative count (RC) predictions. We used a machine
learning approach to create the prediction models, which exploit conserved patterns in the domain architecture of BGC classes. Currently, ufBGCtoolbox includes 150 BGC domains and RC prediction models for 24 BGC classes
designed for the analysis of marine metagenomic data.


### Bibliography
Blin, K., Medema, M. H., Kottmann, R., Lee, S. Y., & Weber, T. (2016). The antiSMASH database, a comprehensive database of microbial secondary metabolite biosynthetic gene clusters. Nucl. Acids. Res, in press, 1–5. 
http://doi.org/10.1093/nar/gkw960
***
  
Cimermancic, P., Medema, M. H., Claesen, J., Kurita, K., Wieland Brown, L. C., Mavrommatis, K., … Fischbach, M. A. (2014). Insights into secondary metabolism from a global analysis of prokaryotic biosynthetic gene clusters. Cell, 158(2), 412–421. http://doi.org/10.1016/j.cell.2014.06.034 
 
Fischbach, M., & Voigt, C. a. (2010). Prokaryotic gene clusters: a rich toolbox for synthetic biology. Biotechnology Journal, 5(12), 1277–96. http://doi.org/10.1002/biot.201000181  

Medema, M. H., & Fischbach, M. A. (2015). Computational approaches to natural product discovery. 
http://doi.org/10.1038/nCHeMBIO.1884  

Weber, T., Blin, K., Duddela, S., Krug, D., Kim, H. U., Bruccoleri, R., … Medema, M. H. (2015). antiSMASH 3 . 0 –– a comprehensive resource for the genome mining of biosynthetic gene clusters, 1–7. http://doi.org/10.1093/nar/gkv437  

Weber, T., & Kim, H. U. (2016). The secondary metabolite bioinformatics portal: Computational tools to facilitate synthetic biology of secondary metabolite production. Synthetic and Systems Biotechnology, 1, 69–79. 
http://doi.org/10.1016/j.synbio.2015.12.002  

Wilson, M. C., & Piel, J. (2013). Metagenomic approaches for exploiting uncultivated bacteria as a resource for novel biosynthetic enzymology. Chemistry & Biology, 20(5), 636–47. http://doi.org/10.1016/j.chembiol.2013.04.011  
