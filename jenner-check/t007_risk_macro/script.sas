/* Caller for the %RISK utility macro, defined at the bottom of
   SL/SUPERLEARNER_JSS_040312.sas alongside %SUPERLEARNER itself. It scores
   one or more candidate prediction columns (YHAT) against the true outcome
   (Y) using either squared-error (L2) or negative Bernoulli loglikelihood
   (LOG) loss, aggregating per independent unit (BY &ID) before averaging --
   this is exactly what %SUPERLEARNER calls twice per run: once to rank
   candidate estimators by cross-validated risk (title2 'CONSTRUCT AND SAVE
   CROSS VALIDATED...' section) and once more to report final risk on the
   training/test data.

   The macro body is copied verbatim from SUPERLEARNER_JSS_040312.sas. Mock
   data below has two candidate prediction columns (p_MEAN, p_LOGIT) against
   a binary outcome Y, in the shape %SUPERLEARNER builds internally after
   running each candidate estimator -- i.e. this is the RISK step that
   would run right after the %MEAN/%LOGIT bundles in this same PR. */

%MACRO RISK(DSN=, Y=, YHAT=, WEIGHTS=, LOSS=, ID=, T=);
%LET P = %sysfunc(countw(&YHAT));
proc sort data=&DSN; by &ID &T; run;
%IF &LOSS=L2 %THEN %DO;
 data loss;
  set &DSN;
  by &ID &T;
  retain %DO kkk = 1 %TO &P; loss_&kkk %END; ;
  array loss{&P} %DO kkk = 1 %TO &P; loss_&kkk %END; ;
  array yhat{&P} %DO kkk = 1 %TO &P; %SCAN(&YHAT, &kkk, ' ') %END; ;
  if first.&ID then do; do i=1 to &P; loss{i} = 0; end; end;
  do i=1 to &P;
   loss{i} = loss{i} +
   %IF &WEIGHTS ne %THEN &WEIGHTS*((&Y-yhat{i})**2);
   %ELSE (&Y-yhat{i})**2; ;
  end;
  if last.&ID;
  %DO _i=1 %TO &P; label loss_&_i = %BQUOTE(%SCAN(&YHAT, &_i, " ")); %END;
 run;
 title3 "L2-loss: &DSN";
 proc means;
  VAR %DO kkk = 1 %TO &P; loss_&kkk %END; ;
  output out=RISK_sum;
 run;
%END;
%ELSE %IF &LOSS=LOG %THEN %DO;
 data loss;
  set &DSN;
  by &ID &T;
  retain %DO kkk = 1 %TO &P; loss_&kkk %END; ;
  array loss{&P} %DO kkk = 1 %TO &P; loss_&kkk %END; ;
  array yhat{&P} %DO kkk = 1 %TO &P; %SCAN(&YHAT, &kkk, ' ') %END; ;
  if first.&ID then do; do i=1 to &P; loss{i} = 0; end; end;
  do i=1 to &P;
   loss{i} = loss{i} +
   %IF &WEIGHTS ne %THEN -2*&WEIGHTS*(&Y*log(yhat{i}) + (1-&Y)*log(1-yhat{i}));
   %ELSE -2*(&Y*log(yhat{i}) + (1-&Y)*log(1-yhat{i})); ;
  end;
  if last.&ID;
  %DO _i=1 %TO &P; label loss_&_i = %BQUOTE(%SCAN(&YHAT, &_i, " ")); %END;
 run;
 title3 "Log-loss: &DSN";
 proc means;
  VAR %DO kkk = 1 %TO &P; loss_&kkk %END; ;
  output out=RISK_sum;
 run;
%END;
%MEND RISK;

/* Mock scored data: binary outcome Y, plus two candidate predictions
   already fit (as p_MEAN and p_LOGIT would be after the %MEAN / %LOGIT
   base learners run inside %SUPERLEARNER's cross-validation loop). */
data scored;
 input ID Y p_MEAN p_LOGIT;
 datalines;
1 1 0.60 0.71
2 0 0.60 0.22
3 1 0.60 0.88
4 0 0.60 0.14
5 1 0.60 0.66
6 1 0.60 0.55
7 0 0.60 0.09
8 1 0.60 0.79
9 0 0.60 0.18
10 1 0.60 0.61
;
run;

%RISK(DSN=scored, Y=Y, YHAT=p_MEAN p_LOGIT, WEIGHTS=, LOSS=LOG, ID=ID);

title2 "LOG risk summary (RISK_sum)";
proc print data=RISK_sum; run;
