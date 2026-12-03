
/*===========================================================
   PROJECT: AUTOMOBILE MARKET ANALYSIS AND PRICE PREDICTION
   STEP 7: CORRELATION ANALYSIS
   DATASET: SASHELP.CARS (Cleaned Dataset)
===========================================================*/

/* 1. CONNECT TO EXISTING CAS SESSION */

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;


/* 2. PEARSON CORRELATION ANALYSIS */

TITLE "Correlation Analysis of Automobile Variables";

PROC CORR DATA=MYCAS.CARS_CLEANED
    PEARSON
    NOSIMPLE;

    VAR MSRP
        EngineSize
        Cylinders
        Horsepower
        MPG_City
        MPG_Highway
        Weight
        Wheelbase
        Length;
RUN;


/* 3. HISTOGRAM OF AUTOMOBILE PRICES */

TITLE "Histogram of Automobile Prices";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    HISTOGRAM MSRP;
    DENSITY MSRP;
    XAXIS LABEL="Manufacturer Suggested Retail Price ($)";
    YAXIS LABEL="Frequency";
RUN;


/* 4. HISTOGRAM OF HORSEPOWER */

TITLE "Histogram of Horsepower";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    HISTOGRAM Horsepower;
    DENSITY Horsepower;
    XAXIS LABEL="Horsepower";
    YAXIS LABEL="Frequency";
RUN;


/* 5. HISTOGRAM OF ENGINE SIZE */

TITLE "Histogram of Engine Size";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    HISTOGRAM EngineSize;
    DENSITY EngineSize;
    XAXIS LABEL="Engine Size (Litres)";
    YAXIS LABEL="Frequency";
RUN;


/* 6. SCATTER PLOT: HORSEPOWER VS PRICE */

TITLE "Correlation Between Horsepower and Automobile Price";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    SCATTER X=Horsepower Y=MSRP;
    REG X=Horsepower Y=MSRP;
    XAXIS LABEL="Horsepower";
    YAXIS LABEL="Automobile Price ($)";
RUN;


/* 7. SCATTER PLOT: ENGINE SIZE VS PRICE */

TITLE "Correlation Between Engine Size and Automobile Price";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    SCATTER X=EngineSize Y=MSRP;
    REG X=EngineSize Y=MSRP;
    XAXIS LABEL="Engine Size (Litres)";
    YAXIS LABEL="Automobile Price ($)";
RUN;


/* 8. SCATTER PLOT: CITY MILEAGE VS PRICE */

TITLE "Correlation Between City Mileage and Automobile Price";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    SCATTER X=MPG_City Y=MSRP;
    REG X=MPG_City Y=MSRP;
    XAXIS LABEL="City Mileage (MPG)";
    YAXIS LABEL="Automobile Price ($)";
RUN;


/* 9. SCATTER PLOT: WEIGHT VS PRICE */

TITLE "Correlation Between Weight and Automobile Price";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    SCATTER X=Weight Y=MSRP;
    REG X=Weight Y=MSRP;
    XAXIS LABEL="Vehicle Weight (LBS)";
    YAXIS LABEL="Automobile Price ($)";
RUN;


/* END OF STEP 7 */

TITLE;
