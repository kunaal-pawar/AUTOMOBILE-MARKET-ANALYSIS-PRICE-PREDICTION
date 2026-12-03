
/*===========================================================
  PROJECT: AUTOMOBILE MARKET ANALYSIS AND PRICE PREDICTION
  STEP 8: REGRESSION ANALYSIS
===========================================================*/

/* 1. CONNECT TO EXISTING CAS SESSION */

LIBNAME MYCAS CAS
    CASLIB="CASUSER(aashika.patni241@vit.edu)"
    SESSREF=MYSESSION;


/* 2. SIMPLE LINEAR REGRESSION */

TITLE "Simple Linear Regression: Horsepower vs Automobile Price";

PROC REG DATA=MYCAS.CARS_CLEANED;
    MODEL MSRP = Horsepower;
RUN;
QUIT;

TITLE;


/*===========================================================
  3. MULTIPLE LINEAR REGRESSION
===========================================================*/

TITLE "Multiple Linear Regression for Automobile Price Prediction";

PROC REG DATA=MYCAS.CARS_CLEANED;

    MODEL MSRP = Horsepower
                 EngineSize
                 Cylinders
                 Weight
                 MPG_City
                 Wheelbase
                 Length;

RUN;
QUIT;

TITLE;


/*===========================================================
  4. MULTICOLLINEARITY ANALYSIS USING VIF
===========================================================*/

TITLE "Multicollinearity Analysis Using VIF";

PROC REG DATA=MYCAS.CARS_CLEANED;

    MODEL MSRP = Horsepower
                 EngineSize
                 Cylinders
                 Weight
                 MPG_City
                 Wheelbase
                 Length
                 / VIF TOL;

RUN;
QUIT;

TITLE;


/*===========================================================
  5. REDUCED MULTIPLE LINEAR REGRESSION MODEL
  Excluding Length
===========================================================*/

TITLE "Reduced Multiple Regression Model";

PROC REG DATA=MYCAS.CARS_CLEANED;

    MODEL MSRP = Horsepower
                 EngineSize
                 Cylinders
                 Weight
                 MPG_City
                 Wheelbase
                 / VIF TOL;

RUN;
QUIT;

TITLE;
