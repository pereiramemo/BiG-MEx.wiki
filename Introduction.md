The secondary metabolism (SM) of microorganisms comprises a large diversity of functions and compounds that play an important role in their ecology and physiology. In addition, SM produces a variety of products that are highly valuable for industrial and medical applications. The genes involved in these metabolic pathways are commonly organized in Biosynthetic Gene Clusters (BGCs): physically clustered genes that encode the biosynthetic enzymes of a pathway (Fischbach & Voigt, 2010).

Although, the identification of BGCs in sequenced genomes has been an active area of research (e.g. Cimermancic et al., 2014; Weber et al., 2015; Blin et al., 2016) there is a huge reservoir of microbial functional diversity in the environment that is not represented in sequenced genome databases (Wilson & Piel, 2013). Metagenomics offers a unique opportunity to mine microbial taxa from a wide range of environments for novel BGCs (Medema & Fischbach, 2015). However, our ability to exploit this data is hindered by computational limitations. Mainly, this derives from the complexity and high volume of metagenomic data, and the fact that current sequencing technologies produce sequence reads orders of magnitude shorter in length compared to full-length BGC nucleotide sequences (Wilson & Piel, 2013). 

To address such limitations, we developed the ultra-fast biosynthetic gene cluster metagenomic exploration tool (BiG-MEx). BiG-MEx consists of three modules for the mining of domain and full-length BGCs sequences:

1. Fast identification of  150 biosynthetic protein domains (representing 44 BGC classes) from short-read sequence data; 
2. Domain-based phylogenomic analysis of biosynthetic diversity; In this module, we included the reference phylogenies of 54 different domains to perform the phylogenetic placement.
3. Machine-learning prediction models of relative counts (abundances) of BGC classes and subclasses; To generate these models, we exploit the conserved patterns in the domain architecture of BGCs. We provide environment and taxon-specific BGCs class abundance prediction models.


### Bibliography

Blin, K., Medema, M. H., Kottmann, R., Lee, S. Y., & Weber, T. (2016). The antiSMASH database, a comprehensive database of microbial secondary metabolite biosynthetic gene clusters. Nucl. Acids. Res, in press, 1–5. http://doi.org/10.1093/nar/gkw960  

Cimermancic, P., Medema, M. H., Claesen, J., Kurita, K., Wieland Brown, L. C., Mavrommatis, K., … Fischbach, M. A. (2014). Insights into secondary metabolism from a global analysis of prokaryotic biosynthetic gene clusters. Cell, 158(2), 412–421. http://doi.org/10.1016/j.cell.2014.06.034 
 
Fischbach, M., & Voigt, C. a. (2010). Prokaryotic gene clusters: a rich toolbox for synthetic biology. Biotechnology Journal, 5(12), 1277–96. http://doi.org/10.1002/biot.201000181  

Medema, M. H., & Fischbach, M. A. (2015). Computational approaches to natural product discovery. 
http://doi.org/10.1038/nCHeMBIO.1884  

Wilson, M. C., & Piel, J. (2013). Metagenomic approaches for exploiting uncultivated bacteria as a resource for novel biosynthetic enzymology. Chemistry & Biology, 20(5), 636–47. http://doi.org/10.1016/j.chembiol.2013.04.011  
