/*====================================================
  STEP 14: OLD MODEL VS NEW MODEL COMPARISON
====================================================*/

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;


/* 1. Train the OLD simple regression model */

ODS OUTPUT ParameterEstimates=WORK.OLD_COEFFICIENTS;

PROC REG DATA=MYCAS.CARS_SPLIT;
    WHERE PARTITION="TRAIN";
    MODEL MSRP = Horsepower;
RUN;
QUIT;

ODS OUTPUT CLOSE;


/* 2. Extract old model coefficients */

PROC SQL NOPRINT;

    SELECT Estimate INTO :old_b0
    FROM WORK.OLD_COEFFICIENTS
    WHERE UPCASE(Variable)="INTERCEPT";

    SELECT Estimate INTO :old_b1
    FROM WORK.OLD_COEFFICIENTS
    WHERE UPCASE(Variable)="HORSEPOWER";

QUIT;


/* 3. Predict prices using OLD model on TEST data */

DATA MYCAS.OLD_TEST_PREDICTIONS;

    SET MYCAS.CARS_SPLIT;
    WHERE PARTITION="TEST";

    Predicted_MSRP = &old_b0 + (&old_b1 * Horsepower);

RUN;


/* 4. Calculate average actual test price */

PROC SQL NOPRINT;

    SELECT MEAN(MSRP)
    INTO :test_mean
    FROM MYCAS.TEST_PREDICTIONS;

QUIT;


/* 5. Combine OLD and NEW model predictions in WORK */

/* 5. Combine OLD and NEW model predictions in WORK */

DATA WORK.MODEL_ERRORS;

    LENGTH Model $30;

    SET MYCAS.OLD_TEST_PREDICTIONS (IN=OldModel)
        MYCAS.TEST_PREDICTIONS (IN=NewModel);

    IF OldModel THEN Model="Old Model";
    ELSE IF NewModel THEN Model="New Model";

    Absolute_Error = ABS(MSRP-Predicted_MSRP);

    Squared_Error = (MSRP-Predicted_MSRP)**2;

    IF MSRP > 0 THEN
        Percentage_Error = (Absolute_Error/MSRP)*100;

    Squared_Total = (MSRP-&test_mean)**2;

RUN;

/* 6. Calculate model performance metrics */

PROC SQL;

    CREATE TABLE WORK.MODEL_COMPARISON AS

    SELECT
        Model,

        MEAN(Absolute_Error) AS MAE,

        SQRT(MEAN(Squared_Error)) AS RMSE,

        MEAN(Percentage_Error) AS MAPE,

        1 - (SUM(Squared_Error)/SUM(Squared_Total))
            AS R_Square

    FROM WORK.MODEL_ERRORS

    GROUP BY Model;

QUIT;


/* 7. Display comparison results */

TITLE "Old Model vs New Model Performance Comparison";

PROC PRINT DATA=WORK.MODEL_COMPARISON NOOBS;

    FORMAT MAE RMSE DOLLAR12.2
           MAPE 8.2
           R_Square 8.4;

RUN;

TITLE;


/* 8. Verify test records */

TITLE "Test Records Used for Model Comparison";

PROC FREQ DATA=WORK.MODEL_ERRORS;
    TABLES Model;
RUN;

TITLE;