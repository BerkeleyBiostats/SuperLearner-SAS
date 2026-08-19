/* Caller for the %SRS utility macro, defined at the bottom of
   SL/SUPERLEARNER_JSS_040312.sas alongside %SUPERLEARNER itself
   ("UTILITY MACROS FOR %SUPERLEARNER"). %SRS does simple random sampling
   without replacement by drawing a ranuni() threshold per row and keeping
   rows below the requested sampling probability -- the building block
   %STRAT_SRS uses twice (once per outcome stratum) to get an
   outcome-stratified subsample for cross-validation fold assignment.

   The macro body is copied verbatim from SUPERLEARNER_JSS_040312.sas. Mock
   input data below is a small cohort in the same ID/W-covariate shape
   sl_2015-11-30.sas simulates. */

%MACRO SRS(DSN, OUTDATA, SEED=715, SAMP_PROB=);
 data &OUTDATA;
  set &DSN nobs=nobs;
  rand=ranuni(&SEED);
  if rand le &SAMP_PROB;
  drop rand;
 run;
%MEND SRS;

data cohort;
 input ID W1 W2 W3;
 datalines;
1 0 1 0.523
2 1 0 -0.812
3 1 1 1.204
4 0 0 -0.331
5 0 1 0.997
6 1 0 0.115
7 0 1 -1.442
8 1 1 0.660
9 0 0 -0.219
10 1 0 0.842
11 0 1 -0.955
12 1 1 1.310
13 0 0 0.240
14 1 0 -0.660
15 0 1 -0.115
16 1 1 0.780
17 1 0 -1.120
18 0 1 0.430
19 0 0 -0.560
20 1 1 1.005
;
run;

%SRS(DSN=cohort, OUTDATA=sample_half, SEED=415, SAMP_PROB=0.5);

title2 "SRS sample (SAMP_PROB=0.5) out of 20-row cohort";
proc print data=sample_half; run;

proc sql;
 select count(*) as n_sampled from sample_half;
quit;
