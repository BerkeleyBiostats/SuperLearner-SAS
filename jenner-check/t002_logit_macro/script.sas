/* Caller for the %LOGIT candidate-estimator macro from SL/library/LOGIT.sas.
   %LOGIT is one of the pluggable base learners in the SuperLearner ensemble
   (called from SUPERLEARNER_JSS_040312.sas once per cross-validation fold
   per candidate in SL_LIBRARY): it fits a logistic regression of Y on the
   full covariate set and writes the fitted linear-predictor rule out as a
   small .sas program fragment via ODS OUTPUT ParameterEstimates.

   The macro body is copied verbatim from SL/library/LOGIT.sas. Mock training
   data below stands in for the simulated cohort sl_2015-11-30.sas builds;
   WD is redirected from the original hardcoded Windows path (&home\fits) to
   the current work directory so `file "&WD\f_LOGIT.sas";` lands somewhere
   Jenner can write to. */

%MACRO LOGIT(TRAIN, Y, Y_TYPE, X, ID, T, WEIGHTS, SEED, WD);
title3 "LOGIT";
title4 "FITTING: LOGISTIC REGRESSION";
title5 "VARIABLE SELECTION: ALL";
proc logistic data=&TRAIN descending;
 model &Y = &X;
 %IF &WEIGHTS ne %THEN %DO; weight &WEIGHTS; %END;
 ods output ParameterEstimates=_MyCoef;
run;
data _null_;
 set _MyCoef end=eof;
 file "&WD.f_LOGIT.sas";
 if _n_ = 1 then put "p_LOGIT = 1/(1+exp(-1*(";
 if Variable="Intercept" then put Estimate;
 else put "+" Estimate "*" Variable ;
 if eof then put ")));" ;
run;
proc datasets lib=work; delete _: ; run; quit;
%MEND LOGIT;

/* Mock cohort: same shape as the SuperLearner simulation (binary outcome Y,
   a handful of predictors W1..W3), small and inline. */
data cohort;
 input ID Y W1 W2 W3;
 datalines;
1 1 0 1 0.523
2 0 1 0 -0.812
3 1 1 1 1.204
4 0 0 0 -0.331
5 1 0 1 0.997
6 1 1 0 0.115
7 0 0 1 -1.442
8 1 1 1 0.660
9 0 0 0 -0.219
10 1 1 0 0.842
11 0 0 1 -0.955
12 1 1 1 1.310
13 1 0 0 0.240
14 0 1 0 -0.660
15 0 0 1 -0.115
16 1 1 1 0.780
17 0 1 0 -1.120
18 1 0 1 0.430
19 0 0 0 -0.560
20 1 1 1 1.005
;
run;

%LET WD = %sysfunc(pathname(work))/;

%LOGIT(TRAIN=cohort, Y=Y, Y_TYPE=BIN, X=W1 W2 W3, ID=ID, T=, WEIGHTS=, SEED=415, WD=&WD);

data _null_;
 infile "&WD.f_LOGIT.sas";
 input;
 put _infile_;
run;
