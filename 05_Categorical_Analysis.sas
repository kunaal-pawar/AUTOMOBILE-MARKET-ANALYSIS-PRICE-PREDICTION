
/*=========================================================
  PROJECT: Automobile Market Analysis and Price Prediction
  STEP 5: CATEGORICAL DATA ANALYSIS
=========================================================*/

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;

/* 1. Distribution of Car Types */

TITLE "Distribution of Car Types";

PROC FREQ DATA=MYCAS.CARS_CLEANED;
    TABLES Type / NOCUM PLOTS=FREQPLOT;
RUN;

/* 2. Distribution of Car Origins */

TITLE "Distribution of Car Origins";

PROC FREQ DATA=MYCAS.CARS_CLEANED;
    TABLES Origin / NOCUM PLOTS=FREQPLOT;
RUN;

/* 3. Distribution of Drivetrain */

TITLE "Distribution of Drivetrain";

PROC FREQ DATA=MYCAS.CARS_CLEANED;
    TABLES DriveTrain / NOCUM PLOTS=FREQPLOT;
RUN;

/* 4. Car Type vs Origin */

TITLE "Car Type vs Car Origin";

PROC FREQ DATA=MYCAS.CARS_CLEANED;
    TABLES Type*Origin / CHISQ;
RUN;

/* 5. Car Type vs Drivetrain */

TITLE "Car Type vs Drivetrain";

PROC FREQ DATA=MYCAS.CARS_CLEANED;
    TABLES Type*DriveTrain / CHISQ;
RUN;

TITLE;
