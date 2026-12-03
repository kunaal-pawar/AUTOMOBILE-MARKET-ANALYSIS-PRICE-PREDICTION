/* Version 2 - Updated MarketIQ Model Performance Analysis */
/*====================================================
  STEP 10: MODEL PERFORMANCE COMPARISON GRAPHS
  Project: MarketIQ
====================================================*/

/* 1. Display MAE comparison */

TITLE "MAE Comparison: Old Model vs New Model";

PROC SGPLOT DATA=WORK.MODEL_COMPARISON;
    VBAR Model / RESPONSE=MAE
                 DATALABEL
                 FILLATTRS=(COLOR=CX4472C4);
    YAXIS LABEL="Mean Absolute Error (MAE)";
    XAXIS LABEL="Regression Models";
RUN;


/* 2. Display RMSE comparison */

TITLE "RMSE Comparison: Old Model vs New Model";

PROC SGPLOT DATA=WORK.MODEL_COMPARISON;
    VBAR Model / RESPONSE=RMSE
                 DATALABEL
                 FILLATTRS=(COLOR=CX70AD47);
    YAXIS LABEL="Root Mean Squared Error (RMSE)";
    XAXIS LABEL="Regression Models";
RUN;


/* 3. Display MAPE comparison */

TITLE "MAPE Comparison: Old Model vs New Model";

PROC SGPLOT DATA=WORK.MODEL_COMPARISON;
    VBAR Model / RESPONSE=MAPE
                 DATALABEL
                 FILLATTRS=(COLOR=CXED7D31);
    YAXIS LABEL="Mean Absolute Percentage Error (%)";
    XAXIS LABEL="Regression Models";
RUN;


/* 4. Display R-Square comparison */

TITLE "R-Square Comparison: Old Model vs New Model";

PROC SGPLOT DATA=WORK.MODEL_COMPARISON;
    VBAR Model / RESPONSE=R_Square
                 DATALABEL
                 FILLATTRS=(COLOR=CX8064A2);
    YAXIS LABEL="R-Square";
    XAXIS LABEL="Regression Models";
RUN;

TITLE;
