
/*=========================================================
  PROJECT: Automobile Market Analysis and Price Prediction
  STEP 3: DATA CLEANING
=========================================================*/

/* Use the existing CAS session: MYSESSION */

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;

/* 1. Check missing values */

TITLE "Missing Value Analysis";

PROC MEANS DATA=MYCAS.CARS_PROJECT_CHECK N NMISS;
RUN;

/* 2. Check distinct records using CAS action */

TITLE "Duplicate Record Analysis";

PROC CAS;
    simple.distinct /
        table={
            name="CARS_PROJECT_CHECK",
            caslib="CASUSER(aashika.patni241@vit.edu)"
        },
        inputs={
            "Make", "Model", "Type", "Origin",
            "DriveTrain", "MSRP", "Invoice",
            "EngineSize", "Cylinders", "Horsepower",
            "MPG_City", "MPG_Highway",
            "Weight", "Wheelbase", "Length"
        },
        casOut={
            name="CARS_UNIQUE",
            caslib="CASUSER(aashika.patni241@vit.edu)",
            replace=TRUE
        };
QUIT;

/* 3. Create cleaned dataset */

DATA MYCAS.CARS_CLEANED;
    SET MYCAS.CARS_PROJECT_CHECK;

    IF MISSING(Cylinders) THEN
        Cylinders = 6;
RUN;

/* 4. Verify cleaned dataset */

TITLE "Cleaned Dataset Verification";

PROC MEANS DATA=MYCAS.CARS_CLEANED
    N NMISS MEAN MIN MAX;
RUN;

TITLE;
