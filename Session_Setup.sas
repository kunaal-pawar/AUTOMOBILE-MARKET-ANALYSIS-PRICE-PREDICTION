
/*=========================================================
  PROJECT: MarketIQ - Automobile Market Analysis
  SESSION SETUP: RECONNECT AND LOAD SAVED DATA
=========================================================*/

/* Start CAS session */
CAS MYSESSION;

/* Assign CAS library */
LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;

/* Load original project dataset */
PROC CASUTIL;
    LOAD CASDATA="CARS_PROJECT.sashdat"
         INCASLIB="CASUSER(aashika.patni241@vit.edu)"
         OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
         CASOUT="CARS_PROJECT"
         REPLACE;

    LOAD CASDATA="CARS_CLEANED.sashdat"
         INCASLIB="CASUSER(aashika.patni241@vit.edu)"
         OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
         CASOUT="CARS_CLEANED"
         REPLACE;

    LOAD CASDATA="CARS_SPLIT.sashdat"
         INCASLIB="CASUSER(aashika.patni241@vit.edu)"
         OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
         CASOUT="CARS_SPLIT"
         REPLACE;

    LOAD CASDATA="TEST_PREDICTIONS.sashdat"
         INCASLIB="CASUSER(aashika.patni241@vit.edu)"
         OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
         CASOUT="TEST_PREDICTIONS"
         REPLACE;

    LOAD CASDATA="OLD_TEST_PREDICTIONS.sashdat"
         INCASLIB="CASUSER(aashika.patni241@vit.edu)"
         OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
         CASOUT="OLD_TEST_PREDICTIONS"
         REPLACE;
RUN;

/* Verify loaded tables */
PROC DATASETS LIB=MYCAS;
RUN;
