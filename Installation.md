BiG-MEx is a complex workflow that consists of five docker images: 
1. epereira/bgc_dom_annot  
2. epereira/bgc_dom_amp_div  
3. epereira/bgc_dom_meta_div  
4. epereira/bgc_dom_merge_div  
5. epereira/bgc_class_pred  

Before running BiG-MEx it is necessary to install [docker](https://www.docker.com/).

Then just clone the github repository:
```
git clone https://github.com/pereiramemo/BiG-MEx.git
```

All images are in [dockerhub](https://hub.docker.com/). These will be downloaded automatically the first time you run the scripts. The download may take a few minutes (depending on your internet speed connection), since the images contain a considerable amount of data.

If you are updating a previous version, it is recommended to remove the old images and do a fresh download:
```
docker rmi $(docker  images -q  epereira/bgc_dom_annot)
docker rmi $(docker  images -q  epereira/bgc_dom_amp_div)
docker rmi $(docker  images -q  epereira/bgc_dom_meta_div)
docker rmi $(docker  images -q  epereira/bgc_dom_merge_div)
docker rmi $(docker  images -q  epereira/bgc_class_pred)
```
Then, just run the run_bgc_*.bash scripts, and the images will be downloaded from scratch :)
