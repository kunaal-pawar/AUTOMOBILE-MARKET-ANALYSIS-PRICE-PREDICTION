
/*=========================================================
  PROJECT: Automobile Market Analysis and Price Prediction
  STEP 6: DATA VISUALIZATION
=========================================================*/

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;

/* 1. Distribution of Car Prices */

TITLE "Distribution of Automobile Prices";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    HISTOGRAM MSRP;
    DENSITY MSRP;
    XAXIS LABEL="Manufacturer Suggested Retail Price ($)";
    YAXIS LABEL="Frequency";
RUN;

/* 2. Average Price by Car Type */

TITLE "Average Price by Car Type";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    VBAR Type / RESPONSE=MSRP STAT=MEAN;
    YAXIS LABEL="Average Price ($)";
RUN;

/* 3. Average Price by Origin */

TITLE "Average Price by Car Origin";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    VBAR Origin / RESPONSE=MSRP STAT=MEAN;
    YAXIS LABEL="Average Price ($)";
RUN;

/* 4. Horsepower vs Price */

TITLE "Relationship Between Horsepower and Price";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    SCATTER X=Horsepower Y=MSRP;
    REG X=Horsepower Y=MSRP;
    XAXIS LABEL="Horsepower";
    YAXIS LABEL="Price ($)";
RUN;

/* 5. Mileage vs Price */

TITLE "Relationship Between City Mileage and Price";

PROC SGPLOT DATA=MYCAS.CARS_CLEANED;
    SCATTER X=MPG_City Y=MSRP;
    REG X=MPG_City Y=MSRP;
    XAXIS LABEL="City Mileage (MPG)";
    YAXIS LABEL="Price ($)";
RUN;

TITLE;
