
/*=========================================================
 PROJECT: Automobile Market Analysis and Price Prediction
 STEP 2: DATA EXPLORATION
 Dataset: SASHELP.CARS
=========================================================*/

/* Assign CAS library */
LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;

/* 1. Display first 10 observations */
TITLE "First 10 Records of Automobile Dataset";

PROC PRINT DATA=MYCAS.CARS_PROJECT_CHECK (OBS=10);
RUN;

/* 2. Check dataset structure */
TITLE "Dataset Structure";

PROC CONTENTS DATA=MYCAS.CARS_PROJECT_CHECK;
RUN;

/* 3. Frequency of car manufacturers */
TITLE "Car Manufacturer Distribution";

PROC FREQ DATA=MYCAS.CARS_PROJECT_CHECK;
    TABLES Make;
RUN;

/* 4. Frequency of car types */
TITLE "Car Type Distribution";

PROC FREQ DATA=MYCAS.CARS_PROJECT_CHECK;
    TABLES Type;
RUN;

/* 5. Frequency of car origins */
TITLE "Car Origin Distribution";

PROC FREQ DATA=MYCAS.CARS_PROJECT_CHECK;
    TABLES Origin;
RUN;

/* 6. Frequency of drivetrain */
TITLE "Drivetrain Distribution";

PROC FREQ DATA=MYCAS.CARS_PROJECT_CHECK;
    TABLES DriveTrain;
RUN;

TITLE;
