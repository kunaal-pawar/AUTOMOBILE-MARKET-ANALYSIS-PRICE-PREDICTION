
/*=========================================================
  PROJECT: Automobile Market Analysis and Price Prediction
  STEP 4: DESCRIPTIVE STATISTICAL ANALYSIS
=========================================================*/

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;

/* Load cleaned dataset into CAS */

PROC CASUTIL;
    LOAD CASDATA="CARS_CLEANED.sashdat"
         INCASLIB="CASUSER(aashika.patni241@vit.edu)"
         OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
         CASOUT="CARS_CLEANED"
         REPLACE;
QUIT;

/* 1. Basic descriptive statistics */

TITLE "Descriptive Statistical Analysis";

PROC MEANS DATA=MYCAS.CARS_CLEANED
    N MEAN MEDIAN STD VAR MIN MAX Q1 Q3 MAXDEC=2;

    VAR MSRP Invoice EngineSize Cylinders
        Horsepower MPG_City MPG_Highway
        Weight Wheelbase Length;
RUN;

/* 2. Mode analysis */

TITLE "Mode of Automobile Variables";

PROC UNIVARIATE DATA=MYCAS.CARS_CLEANED;
    VAR MSRP EngineSize Cylinders
        Horsepower MPG_City MPG_Highway Weight;
RUN;

/* 3. Summary by car type */

TITLE "Average Price by Car Type";

PROC MEANS DATA=MYCAS.CARS_CLEANED
    MEAN MEDIAN MIN MAX MAXDEC=2;

    CLASS Type;
    VAR MSRP Horsepower MPG_City MPG_Highway Weight;
RUN;

/* 4. Summary by car origin */

TITLE "Average Price by Car Origin";

PROC MEANS DATA=MYCAS.CARS_CLEANED
    MEAN MEDIAN MIN MAX MAXDEC=2;

    CLASS Origin;
    VAR MSRP Horsepower MPG_City MPG_Highway Weight;
RUN;

TITLE;
