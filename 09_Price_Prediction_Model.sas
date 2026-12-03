
/*===========================================================
 PROJECT: AUTOMOBILE MARKET ANALYSIS AND PRICE PREDICTION
 STEP 9: TRAINING AND TESTING
 STEP 10: MODEL EVALUATION
 STEP 11: DASHBOARD PREPARATION
===========================================================*/

/* CONNECT TO EXISTING CAS SESSION */

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;


/*===========================================================
 STEP 9.1: SPLIT DATA INTO TRAINING AND TESTING
===========================================================*/

TITLE "Creating Training and Testing Datasets";

DATA MYCAS.CARS_SPLIT;
    CALL STREAMINIT(12345);
    SET MYCAS.CARS_CLEANED;

    IF RAND("UNIFORM") <= 0.80 THEN
        PARTITION = "TRAIN";
    ELSE
        PARTITION = "TEST";
RUN;

/* Check training and testing records */

PROC FREQ DATA=MYCAS.CARS_SPLIT;
    TABLES PARTITION;
RUN;


/*===========================================================
 STEP 9.2: TRAIN THE REGRESSION MODEL
===========================================================*/

TITLE "Training Multiple Regression Price Prediction Model";

ODS OUTPUT ParameterEstimates=WORK.MODEL_COEFFICIENTS;

PROC REG DATA=MYCAS.CARS_SPLIT;

    WHERE PARTITION = "TRAIN";

    MODEL MSRP = Horsepower
                 EngineSize
                 Cylinders
                 Weight
                 MPG_City
                 Wheelbase;

    OUTPUT OUT=MYCAS.TRAIN_PREDICTIONS
           PREDICTED=Predicted_MSRP
           RESIDUAL=Residual;

RUN;
QUIT;

ODS OUTPUT CLOSE;


/*===========================================================
 STEP 9.3: EXTRACT ACTUAL MODEL COEFFICIENTS
===========================================================*/

PROC SQL NOPRINT;

    SELECT Estimate INTO :b0
    FROM WORK.MODEL_COEFFICIENTS
    WHERE UPCASE(Variable)="INTERCEPT";

    SELECT Estimate INTO :b1
    FROM WORK.MODEL_COEFFICIENTS
    WHERE UPCASE(Variable)="HORSEPOWER";

    SELECT Estimate INTO :b2
    FROM WORK.MODEL_COEFFICIENTS
    WHERE UPCASE(Variable)="ENGINESIZE";

    SELECT Estimate INTO :b3
    FROM WORK.MODEL_COEFFICIENTS
    WHERE UPCASE(Variable)="CYLINDERS";

    SELECT Estimate INTO :b4
    FROM WORK.MODEL_COEFFICIENTS
    WHERE UPCASE(Variable)="WEIGHT";

    SELECT Estimate INTO :b5
    FROM WORK.MODEL_COEFFICIENTS
    WHERE UPCASE(Variable)="MPG_CITY";

    SELECT Estimate INTO :b6
    FROM WORK.MODEL_COEFFICIENTS
    WHERE UPCASE(Variable)="WHEELBASE";

QUIT;

/* Display extracted coefficients */

%PUT Intercept=&b0;
%PUT Horsepower=&b1;
%PUT EngineSize=&b2;
%PUT Cylinders=&b3;
%PUT Weight=&b4;
%PUT MPG_City=&b5;
%PUT Wheelbase=&b6;


/*===========================================================
 STEP 9.4: PREDICT PRICES FOR TESTING DATA
===========================================================*/

TITLE "Automobile Price Prediction on Testing Data";

DATA MYCAS.TEST_PREDICTIONS;

    SET MYCAS.CARS_SPLIT;

    WHERE PARTITION = "TEST";

    /* Calculate predicted automobile price */

    Predicted_MSRP = &b0
                   + (&b1 * Horsepower)
                   + (&b2 * EngineSize)
                   + (&b3 * Cylinders)
                   + (&b4 * Weight)
                   + (&b5 * MPG_City)
                   + (&b6 * Wheelbase);

    /* Calculate prediction errors */

    Residual = MSRP - Predicted_MSRP;

    Absolute_Error = ABS(Residual);

    Squared_Error = Residual**2;

    IF MSRP > 0 THEN
        Percentage_Error =
            (Absolute_Error / MSRP) * 100;

RUN;

/* Verify testing dataset */

PROC CONTENTS DATA=MYCAS.TEST_PREDICTIONS;
RUN;

/* Display first 10 predictions */

PROC PRINT DATA=MYCAS.TEST_PREDICTIONS (OBS=10);

    VAR Make Model MSRP Predicted_MSRP
        Residual Absolute_Error;

RUN;


/*===========================================================
 STEP 9.5: MODEL PERFORMANCE EVALUATION
===========================================================*/

TITLE "Automobile Price Prediction Model Evaluation";

PROC MEANS DATA=MYCAS.TEST_PREDICTIONS N MEAN;

    VAR Absolute_Error Squared_Error Percentage_Error;

    OUTPUT OUT=MYCAS.MODEL_METRICS
        MEAN(Absolute_Error)=MAE
        MEAN(Squared_Error)=MSE
        MEAN(Percentage_Error)=MAPE;

RUN;

/* Calculate RMSE */

DATA MYCAS.MODEL_METRICS;

    SET MYCAS.MODEL_METRICS;

    RMSE = SQRT(MSE);

RUN;

/* Display final model metrics */

PROC PRINT DATA=MYCAS.MODEL_METRICS;

    VAR MAE MSE RMSE MAPE;

    FORMAT MAE RMSE DOLLAR12.2
           MSE COMMA18.2
           MAPE 8.2;

RUN;

TITLE;


/*===========================================================
 STEP 10.1: ACTUAL VS PREDICTED PRICE VISUALIZATION
===========================================================*/

TITLE "Actual vs Predicted Automobile Prices";

PROC SGPLOT DATA=MYCAS.TEST_PREDICTIONS;

    SCATTER X=MSRP Y=Predicted_MSRP;

    LINEPARM X=0 Y=0 SLOPE=1 /
        LINEATTRS=(COLOR=RED PATTERN=DASH);

    XAXIS LABEL="Actual Automobile Price ($)";
    YAXIS LABEL="Predicted Automobile Price ($)";

RUN;

TITLE;


/*===========================================================
 STEP 10.2: RESIDUAL ANALYSIS
===========================================================*/

TITLE "Residual Analysis of Automobile Price Prediction";

PROC SGPLOT DATA=MYCAS.TEST_PREDICTIONS;

    SCATTER X=Predicted_MSRP Y=Residual;

    REFLINE 0 / AXIS=Y
        LINEATTRS=(COLOR=RED PATTERN=DASH);

    XAXIS LABEL="Predicted Automobile Price ($)";
    YAXIS LABEL="Prediction Residual ($)";

RUN;

TITLE;


/*===========================================================
 STEP 10.3: DISTRIBUTION OF PREDICTION ERRORS
===========================================================*/

TITLE "Distribution of Automobile Price Prediction Errors";

PROC SGPLOT DATA=MYCAS.TEST_PREDICTIONS;

    HISTOGRAM Residual;

    DENSITY Residual;

    REFLINE 0 / AXIS=X
        LINEATTRS=(COLOR=RED PATTERN=DASH);

    XAXIS LABEL="Prediction Error ($)";
    YAXIS LABEL="Frequency";

RUN;

TITLE;


/*===========================================================
 STEP 11.1: PREPARE FINAL DASHBOARD DATASET
===========================================================*/

TITLE "Preparing Automobile Dashboard Dataset";

DATA MYCAS.CARS_DASHBOARD;

    SET MYCAS.TRAIN_PREDICTIONS
        MYCAS.TEST_PREDICTIONS;

    /* Identify training and testing records */

    /* Calculate absolute error */

    IF MISSING(Absolute_Error) THEN
        Absolute_Error = ABS(Residual);

    /* Calculate squared error */

    IF MISSING(Squared_Error) THEN
        Squared_Error = Residual**2;

    /* Calculate percentage error */

    IF MSRP > 0 THEN
        Percentage_Error =
            (Absolute_Error / MSRP) * 100;

RUN;

/* Verify dashboard dataset */

PROC CONTENTS DATA=MYCAS.CARS_DASHBOARD;
RUN;

/* Check total automobile records */

PROC SQL;

    SELECT COUNT(*) AS Total_Automobiles
    FROM MYCAS.CARS_DASHBOARD;

QUIT;

TITLE;


/*===========================================================
 STEP 11.2: SAVE DASHBOARD DATASET
===========================================================*/

PROC CASUTIL;

    SAVE CASDATA="CARS_DASHBOARD"
        INCASLIB="CASUSER(aashika.patni241@vit.edu)"
        OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
        CASOUT="CARS_DASHBOARD.sashdat"
        REPLACE;

QUIT;


/*===========================================================
 STEP 11.3: REPLACE OLD TABLE AND PROMOTE UPDATED DASHBOARD
===========================================================*/

/* Remove existing table with the same name */

PROC CAS;

    TABLE.DROPTABLE /
        CASLIB="CASUSER(aashika.patni241@vit.edu)"
        NAME="CARS_DASHBOARD"
        QUIET=TRUE;

RUN;
QUIT;


/* Reload the updated saved dashboard */

PROC CASUTIL;

    LOAD CASDATA="CARS_DASHBOARD.sashdat"
        INCASLIB="CASUSER(aashika.patni241@vit.edu)"
        CASOUT="CARS_DASHBOARD"
        OUTCASLIB="CASUSER(aashika.patni241@vit.edu)";

QUIT;


/* Promote updated dashboard */


/* Promote updated dashboard with a new name */

PROC CASUTIL;

    PROMOTE CASDATA="CARS_DASHBOARD"
        INCASLIB="CASUSER(aashika.patni241@vit.edu)"
        OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
        CASOUT="CARS_DASHBOARD_V2";

QUIT;



/*===========================================================
 END OF STEP 9, 10 AND 11
===========================================================*/
