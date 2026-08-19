/* Caller for the %LOGIT_CTS01 candidate-estimator macro from
   SL/library/LOGIT_CTS01.sas. It is one of the pluggable base learners in
   the SuperLearner ensemble, meant for continuous outcomes constrained to
   (0,1): it fits a quasi-binomial-style logistic regression using the SAS
   events/trials MODEL syntax (&Y/_ind = &X, with the constant trials
   variable _ind=1 standing in for a single Bernoulli trial per row) and
   writes the fitted rule out as a small .sas program fragment.

   The macro body is copied verbatim from SL/library/LOGIT_CTS01.sas. Mock
   training data below is a (0,1)-bounded continuous outcome with a couple
   of predictors, in the shape sl_2015-11-30.sas's Qbar0 simulation produces
   (that driver's Qbar0 expression is itself a (0,1)-valued probability).
   WD is redirected from the original hardcoded Windows path to the current
   work directory so `file "&WD\f_LOGIT_CTS01.sas";` lands somewhere Jenner
   can write to. */

%MACRO LOGIT_CTS01(TRAIN, Y, Y_TYPE, X, ID, T, WEIGHTS, SEED, WD);
title3 "LOGIT_CTS01";
title4 "FITTING: LOGISTIC REGRESSION FOR CONTINUOUS OUTCOMES in (0,1)";
title5 "VARIABLE SELECTION: ALL";
%LET nX = %sysfunc(countw(&X));
data _temp;
 set &TRAIN;
 _ind = 1;
run;
proc logistic data=_temp;
 model &Y/_ind = &X;
 %IF &WEIGHTS ne %THEN %DO; weight &WEIGHTS; %END;
 ods output ParameterEstimates=_MyCoef;
run;
data _null_;
 set _MyCoef end=eof;
 file "&WD.f_LOGIT_CTS01.sas";
 if _n_ = 1 then put "p_LOGIT_CTS01 = 1/(1+exp(-1*(";
 if Variable="Intercept" then put Estimate;
 else put "+" Estimate "*" Variable ;
 if eof then put ")));" ;
run;
proc datasets lib=work; delete _: ; run; quit;
%MEND LOGIT_CTS01;

/* Mock cohort: Y bounded in (0,1), predictors W1, W2. */
data cohort;
 input ID Y W1 W2;
 datalines;
1 0.72 0.523 1
2 0.18 -0.812 0
3 0.91 1.204 1
4 0.05 -0.331 0
5 0.83 0.997 1
6 0.61 0.115 0
7 0.02 -1.442 0
8 0.88 0.660 1
9 0.11 -0.219 0
10 0.77 0.842 1
11 0.03 -0.955 0
12 0.94 1.310 1
13 0.44 0.240 0
14 0.14 -0.660 0
15 0.10 -0.115 0
16 0.86 0.780 1
17 0.06 -1.120 0
18 0.65 0.430 1
19 0.09 -0.560 0
20 0.90 1.005 1
;
run;

%LET WD = %sysfunc(pathname(work))/;

%LOGIT_CTS01(TRAIN=cohort, Y=Y, Y_TYPE=CTS, X=W1 W2, ID=ID, T=, WEIGHTS=, SEED=415, WD=&WD);

data _null_;
 infile "&WD.f_LOGIT_CTS01.sas";
 input;
 put _infile_;
run;
