/* Caller for the %MEAN candidate-estimator macro from SL/library/MEAN.sas.
   %MEAN is one of the pluggable base learners in the SuperLearner ensemble
   (SL_LIBRARY=MEAN OLS LOGIT_CTS01 NN2 TREE in sl_2015-11-30.sas): it fits
   the unconditional mean of Y as a "null model" baseline and writes the
   fitted prediction rule out as a small .sas program fragment.

   The macro body is copied verbatim from SL/library/MEAN.sas. Mock training
   data below stands in for the simulated cohort sl_2015-11-30.sas builds
   with rand("Bernoulli") / rand("Normal") calls; WD is redirected from the
   original hardcoded Windows path (&home\fits) to the current work directory
   so the macro's `file "&WD\f_MEAN.sas";` step lands somewhere Jenner can
   write to. */

%MACRO MEAN(TRAIN, Y, Y_TYPE, X, ID, T, WEIGHTS, SEED, WD);
title3 "MEAN or NULL MODEL";
title4 "FITTING: UNCONDITIONAL MEAN";
title5 "VARIABLE SELECTION: ALL";
proc means data=&TRAIN mean;
 var &Y;
 %IF &WEIGHTS ne %THEN %DO; weight &WEIGHTS; %END;
 output out=_mean mean=mean;
run;
data _null_;
 set _mean ;
 file "&WD.f_MEAN.sas";
 put "p_MEAN =" mean ";" ;
run;
proc datasets lib=work; delete _: ; run; quit;
%MEND MEAN;

/* Mock cohort: same shape as the SuperLearner simulation (binary outcome Y,
   a handful of predictors W1..W5) but small and inline so the bundle needs
   no external data file. */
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
;
run;

%LET WD = %sysfunc(pathname(work))/;

%MEAN(TRAIN=cohort, Y=Y, Y_TYPE=BIN, X=W1 W2 W3, ID=ID, T=, WEIGHTS=, SEED=415, WD=&WD);

/* Show the prediction rule the macro wrote out, same as SUPERLEARNER_JSS_040312.sas
   does when it stitches candidate fits into F_SuperLearner.sas */
data _null_;
 infile "&WD.f_MEAN.sas";
 input;
 put _infile_;
run;
