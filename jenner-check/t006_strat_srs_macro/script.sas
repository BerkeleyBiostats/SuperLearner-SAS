/* Caller for the %STRAT_SRS utility macro, defined at the bottom of
   SL/SUPERLEARNER_JSS_040312.sas alongside %SUPERLEARNER itself. It does
   outcome-stratified simple random sampling without replacement: split the
   input on the binary outcome Y, call %SRS separately on each stratum with
   its own sampling probability, then stack the two samples back together.
   This is the same stratification logic %SUPERLEARNER's BIN-outcome fold
   assignment uses (see the "%ELSE %IF &Y_TYPE=BIN" branch, which builds
   _Y0/_Y1 strata and assigns folds within each).

   Both macro bodies (%STRAT_SRS and the %SRS it calls) are copied verbatim
   from SUPERLEARNER_JSS_040312.sas. Mock input data below is a small binary
   -outcome cohort in the same ID/W-covariate shape sl_2015-11-30.sas
   simulates. */

%MACRO SRS(DSN, OUTDATA, SEED=715, SAMP_PROB=);
 data &OUTDATA;
  set &DSN nobs=nobs;
  rand=ranuni(&SEED);
  if rand le &SAMP_PROB;
  drop rand;
 run;
%MEND SRS;

%MACRO STRAT_SRS(DSN, OUTDATA, SEED=715, Y_SAMP_PROB=);
 %LET prob_0 = %scan(&Y_SAMP_PROB, 1, " ");
 %LET prob_1 = %scan(&Y_SAMP_PROB, 2, " ");
 data _Y_0; set &DSN; if Y=0; run;
 data _Y_1; set &DSN; if Y=1; run;
 %SRS(DSN=_Y_0, OUTDATA=_sampY_0, SEED=&SEED, SAMP_PROB=&prob_0);
 %SRS(DSN=_Y_1, OUTDATA=_sampY_1, SEED=&SEED, SAMP_PROB=&prob_1);
 data &OUTDATA; set _sampY_0 _sampY_1; run;
 proc datasets lib=work; delete _: ; run; quit;
%MEND STRAT_SRS;

data cohort;
 input ID Y W1 W2;
 datalines;
1 1 0 1
2 0 1 0
3 1 1 1
4 0 0 0
5 1 0 1
6 1 1 0
7 0 0 1
8 1 1 1
9 0 0 0
10 1 1 0
11 0 0 1
12 1 1 1
13 0 0 0
14 0 1 0
15 0 0 1
16 1 1 1
17 0 1 0
18 1 0 1
19 0 0 0
20 1 1 1
;
run;

/* Sample 70% of Y=0 rows and 40% of Y=1 rows, stratified. */
%STRAT_SRS(DSN=cohort, OUTDATA=strat_sample, SEED=415, Y_SAMP_PROB=0.7 0.4);

title2 "Stratified SRS sample (Y_SAMP_PROB=0.7 0.4) out of 20-row cohort";
proc sort data=strat_sample; by ID; run;
proc print data=strat_sample; run;

proc sql;
 select Y, count(*) as n from strat_sample group by Y;
quit;
