BiG-MEx is a complex workflow that consists of five docker images: 
1. epereira/bgc_profiler  
2. epereira/meta_bgc_dom_div  
3. epereira/merge_bgc_dom_div  

Before running BiG-MEx it is necessary to install [docker](https://www.docker.com/) or [singularity](https://sylabs.io/). 

Then just download the run_*.bash scripts from [here](https://github.com/pereiramemo/BiG-MEx#installation), either for docker or singularity
All images are in [dockerhub](https://hub.docker.com/). These will be downloaded automatically the first time you run the scripts. The download may take a few minutes (depending on your internet speed connection) since the images contain a considerable amount of data. When using singularity, the docker images

If you are updating a previous version, it is recommended to remove the old images and do a fresh download:
```
docker rmi $(docker images -q epereira/bgc_profiler)
docker rmi $(docker images -q epereira/meta_bgc_dom_div)
docker rmi $(docker images -q epereira/merge_bgc_dom_meta)
```
Then, just run the run_bgc_*.bash scripts, and the images will be downloaded from scratch :)    
