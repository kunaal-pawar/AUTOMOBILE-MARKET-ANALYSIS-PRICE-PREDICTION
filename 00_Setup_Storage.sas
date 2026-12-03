
/* Connect to CAS using MYSESSION */
CAS MYSESSION;

/* Load the Cars dataset into CASUSER */

PROC CASUTIL;
    LOAD DATA=SASHELP.CARS
        OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
        CASOUT="CARS_PROJECT"
        REPLACE;

    /* Save the CAS table to storage */

    SAVE CASDATA="CARS_PROJECT"
        INCASLIB="CASUSER(aashika.patni241@vit.edu)"
        OUTCASLIB="CASUSER(aashika.patni241@vit.edu)"
        CASOUT="CARS_PROJECT.sashdat"
        REPLACE;

    /* Check saved files */

    LIST FILES
        INCASLIB="CASUSER(aashika.patni241@vit.edu)";
QUIT;
