
/*=========================================================
  PROJECT: MarketIQ - Automobile Market Analysis
  STEP 7: SAVE OLD MODEL PREDICTIONS
=========================================================*/

PROC CASUTIL;
    SAVE INCASLIB="CASUSER(aashika.patni241@vit.edu)"
         OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
         CASDATA="OLD_TEST_PREDICTIONS"
         CASOUT="OLD_TEST_PREDICTIONS.sashdat"
         REPLACE;
RUN;
