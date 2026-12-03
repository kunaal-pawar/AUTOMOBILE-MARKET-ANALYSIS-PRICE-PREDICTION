
/*=========================================================
  PROJECT: MarketIQ - Automobile Market Analysis
  STEP 6: OLD MODEL TEST PREDICTIONS
=========================================================*/

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;

/* Train old simple regression model */

ODS OUTPUT ParameterEstimates=WORK.OLD_COEFFICIENTS;

PROC REG DATA=MYCAS.CARS_SPLIT;
    WHERE PARTITION="TRAIN";
    MODEL MSRP = Horsepower;
RUN;
QUIT;

ODS OUTPUT CLOSE;

/* Extract regression coefficients */

PROC SQL NOPRINT;
    SELECT Estimate INTO :old_b0
    FROM WORK.OLD_COEFFICIENTS
    WHERE UPCASE(Variable)="INTERCEPT";

    SELECT Estimate INTO :old_b1
    FROM WORK.OLD_COEFFICIENTS
    WHERE UPCASE(Variable)="HORSEPOWER";
QUIT;

/* Generate old model test predictions */

DATA MYCAS.OLD_TEST_PREDICTIONS;
    SET MYCAS.CARS_SPLIT;

    IF PARTITION="TEST";

    Predicted_MSRP = &old_b0 + &old_b1*Horsepower;

    Residual = MSRP - Predicted_MSRP;
    Absolute_Error = ABS(Residual);
    Squared_Error = Residual**2;
    Percentage_Error = ABS(Residual/MSRP)*100;
RUN;

/* Verify predictions */

PROC CONTENTS DATA=MYCAS.OLD_TEST_PREDICTIONS;
RUN;

PROC PRINT DATA=MYCAS.OLD_TEST_PREDICTIONS(OBS=10);
RUN;
