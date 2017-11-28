Currently, we provide a general model and two environment-specific models (more to come in the future).

Note: You can use any of these models with run_bgc_class_pred. Assuming you already created the out_dom_annot/counts.tbl file:
```
./run_bgc_class_pred.bash \
out_dom_annot/counts.tbl \
General_model.RData out_class_pred \
--overwrite t \
--verbose t

```

#### Models:
1) General models: [Download](https://github.com/pereiramemo/ufBGCtoolbox/wiki/files/General_model.RData) and [cross validatoin analysis](https://pereiramemo.shinyapps.io/shiny_app_oms_cv/)
2) Ocean models (OMRGC + TARA MAGs): [Download](https://github.com/pereiramemo/ufBGCtoolbox/wiki/files/OMs_model.RData) and [cross validatoin analysis](https://pereiramemo.shinyapps.io/shiny_app_general_cv/)
3) Infunt gut microbiome models (IGD): [Download](https://github.com/pereiramemo/ufBGCtoolbox/wiki/) and [cross validatoin analysis]()

