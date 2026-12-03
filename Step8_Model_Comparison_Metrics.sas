
/*=========================================================
  PROJECT: MarketIQ - Automobile Market Analysis
  STEP 8: MODEL PERFORMANCE COMPARISON
=========================================================*/

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;

/* Combine prediction errors */

DATA WORK.MODEL_ERRORS;
    LENGTH Model $30;

    SET MYCAS.OLD_TEST_PREDICTIONS(DROP=Model IN=OldModel)
        MYCAS.TEST_PREDICTIONS(DROP=Model IN=NewModel);

    IF OldModel THEN Model="Old Model";
    ELSE IF NewModel THEN Model="New Model";
RUN;

/* Calculate MAE, MSE and MAPE */

PROC MEANS DATA=WORK.MODEL_ERRORS NOPRINT;
    CLASS Model;
    VAR Absolute_Error Squared_Error Percentage_Error;

    OUTPUT OUT=WORK.MODEL_METRICS
        MEAN(Absolute_Error)=MAE
        MEAN(Squared_Error)=MSE
        MEAN(Percentage_Error)=MAPE;
RUN;

/* Calculate RMSE */

DATA WORK.MODEL_COMPARISON;
    SET WORK.MODEL_METRICS;

    IF Model NE " " THEN DO;
        RMSE=SQRT(MSE);
        KEEP Model MAE RMSE MAPE;
        OUTPUT;
    END;
RUN;

/* Display comparison results */

TITLE "Old Model vs New Model Performance Comparison";

PROC PRINT DATA=WORK.MODEL_COMPARISON NOOBS;
RUN;

TITLE;
