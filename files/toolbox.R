
###############################################################################
### Create Cross Validation Objects Function
###############################################################################

create_cv_objects <- function( rep = 100, folds = 3, samples_n = 150) {
  
  output <- list()
  subsets <- matrix(ncol = rep, nrow = samples_n)
  
  for (i in 1:rep ) {
    set.seed(i)
    subsets[,i] <- sample(x = 1:samples_n, replace = F)
  }

  folds <- rep(1:folds, samples_n/folds)
  
  output[["matrix"]] <- subsets
  output[["folds"]] <- folds
  return(output)
  
}

###############################################################################
### Performe Cross validation
###############################################################################

run_cv <- function( bgc_classes = bgc_classes, subsets = subsets, 
                    folds = folds, verbose = F ) {

  model_eval_results <- list()
  R <- dim(subsets)[2]
  K <- unique(folds)
  
  for ( b in bgc_classes ) {
  
    doms <- get_domains(bgc_class = b)
    di <- doms %in% colnames(data)
    doms <- doms[di]
  
    if (length(doms) == 0) {
      next
    }
  
    for ( r in 1:R ) {
      for ( k in K ) {
      
        if (verbose == T) {
          print(c(b,r,k))
        }
      
        ##########################################
        ### construct data set
        ##########################################
        i <- folds == k
      
        index_train <- subsets[!i,r]
        index_test <- subsets[i,r]  
      
        x_train <- data[index_train, doms, drop = F ]
        if ( sum(x_train %in% colnames(TBL_CLASS)) > 0 ) {
          next()
        }
      
        y_train <- data[index_train, b, drop = T ]
        x_test <- data[index_test, doms, drop = F ]
        y_test <- data[index_test, b, drop = T ]
      
        ##########################################
        ### train and predict
        ##########################################
      
        models <- class_model_train(y = y_train, 
                                    x = x_train, 
                                    binary_method = "rf", 
                                    regression_method = "lm", 
                                    seed = 111)
      
      
        if ( is.null(models) != T ) {
          pred_out <- class_model_predict(x = x_test, 
          model_c = models$binary_model,
          model_r = models$regression_model)
        }
        
       ##########################################
       ### output
       ##########################################   
      
       real_vs_pred <- data.frame(real = y_test, pred = pred_out)  
       mse <-  mean( (pred_out - y_test )^2 )
       cor <-  cor(y_test, pred_out)
       rep <- paste("rep",r,k,sep = "_")  
      
       model_eval_results[[b]][[rep]][["real_vs_pred"]] <- real_vs_pred 
       model_eval_results[[b]][[rep]][["mse"]] <- mse
       model_eval_results[[b]][[rep]][["cor"]] <- cor
      
     }
   }
  }
  
  return(model_eval_results)

}  
