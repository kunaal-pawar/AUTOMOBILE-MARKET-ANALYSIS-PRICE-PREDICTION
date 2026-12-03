
/* Connect to existing CAS session */

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;

/* Reload the saved dataset */

PROC CASUTIL;
    LOAD CASDATA="CARS_PROJECT.sashdat"
    INCASLIB="CASUSER(aashika.patni241@vit.edu)"
    OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
    CASOUT="CARS_PROJECT_CHECK"
    REPLACE;
QUIT;

/* Check dataset structure */

PROC CONTENTS DATA=MYCAS.CARS_PROJECT_CHECK;
RUN;

/* Check observations and statistics */

PROC MEANS DATA=MYCAS.CARS_PROJECT_CHECK
    N NMISS MEAN MEDIAN MIN MAX;
RUN;
