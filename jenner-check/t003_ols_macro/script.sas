/* Caller for the %OLS candidate-estimator macro from SL/library/OLS.sas.
   %OLS is one of the pluggable base learners in the SuperLearner ensemble,
   used for continuous outcomes (Y_TYPE=CTS): it fits an ordinary least
   squares regression of Y on the full covariate set via PROC REG and writes
   the fitted linear predictor out as a small .sas program fragment.

   The macro body is copied verbatim from SL/library/OLS.sas. Mock training
   data below is a continuous-outcome analog of the cohort sl_2015-11-30.sas
   simulates (that driver uses a binary Y; the SuperLearner macro also
   supports Y_TYPE=CTS, which is what exercises %OLS and %LOGIT_CTS01). WD
   is redirected from the original hardcoded Windows path to the current
   work directory so `file "&WD\f_OLS.sas";` lands somewhere Jenner can
   write to. */

%MACRO OLS(TRAIN, Y, Y_TYPE, X, ID, T, WEIGHTS, SEED, WD);
title3 "OLS";
title4 "FITTING: ORDINARY LEAST SQUARES REGRESSION";
title5 "VARIABLE SELECTION: ALL";
proc reg data=&TRAIN;
 model &Y = &X;
 %IF &WEIGHTS ne %THEN %DO; weight &WEIGHTS; %END;
 ods output ParameterEstimates=_MyCoef;
run;
data _null_;
 set _MyCoef end=eof;
 file "&WD.f_OLS.sas";
 if _n_ = 1 then put "p_OLS = ";
 if Variable="Intercept" then put Estimate;
 else put "+" Estimate "*" Variable ;
 if eof then put ";" ;
run;
proc datasets lib=work; delete _: ; run; quit;
%MEND OLS;

/* Mock cohort: continuous outcome Y with predictors W1..W3. */
data cohort;
 input ID Y W1 W2 W3;
 datalines;
1 5.2 0 1 0.523
2 1.8 1 0 -0.812
3 7.4 1 1 1.204
4 0.6 0 0 -0.331
5 6.1 0 1 0.997
6 4.9 1 0 0.115
7 -0.3 0 1 -1.442
8 6.8 1 1 0.660
9 1.1 0 0 -0.219
10 5.6 1 0 0.842
11 -0.8 0 1 -0.955
12 8.2 1 1 1.310
13 3.4 0 0 0.240
14 1.5 1 0 -0.660
15 0.9 0 1 -0.115
16 6.9 1 1 0.780
17 0.4 1 0 -1.120
18 4.7 0 1 0.430
19 0.8 0 0 -0.560
20 7.1 1 1 1.005
;
run;

%LET WD = %sysfunc(pathname(work))/;

%OLS(TRAIN=cohort, Y=Y, Y_TYPE=CTS, X=W1 W2 W3, ID=ID, T=, WEIGHTS=, SEED=415, WD=&WD);

data _null_;
 infile "&WD.f_OLS.sas";
 input;
 put _infile_;
run;
