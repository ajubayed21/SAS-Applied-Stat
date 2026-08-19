/* mock data standing in for the repo's movies.csv,
   matching its column layout: budget usbox rrating */
data a;
  input budget usbox rrating;
  lnbox = log(usbox);
  lnbudget = log(budget);
  datalines;
4000000 17639 1
15000000 22441 1
15000000 22723 0
5000000 65388 1
15300000 81525 1
4500000 92723 1
1500000 119841 0
5000000 121016 0
20000000 121972 1
1750000 145540 1
4000000 146402 0
20000000 206678 0
6000000 267194 1
8000000 305012 1
12000000 402981 0
3000000 512044 1
25000000 601233 0
7500000 733921 1
2000000 855102 1
30000000 1020445 0
;
run;



/* proc means */

proc means data=a n mean std stderr;
  var lnbox;
run;



/* bootstrap standard error of mean */

proc surveyselect data=a seed=10101 noprint
  out = bootsamples
  method = urs
  samprate = 1
  reps = 1000;
run;

proc means data=bootsamples noprint;
  by replicate;
  var lnbox;
  output out=allmeans mean=lnboxmean;
run;

proc means data=allmeans;
run;



/* bootstrap standard error of median */

proc means data=a median;
  var lnbox;
run;

proc surveyselect data=a seed=10101 noprint
  out = bootsamples
  method = urs
  samprate = 1
  reps = 1000;
run;

proc means data=bootsamples noprint;
  by replicate;
  var lnbox;
  output out=allmedians median=lnboxmedian;
run;

proc means data=allmedians;
run;



/* bootstrap standard errors for regression */

proc reg data=a plots=none;
  model lnbox = lnbudget rrating;
run;

proc surveyselect data=a seed=10101 noprint
  out = bootsamples
  method = urs
  samprate = 1
  reps = 1000;
run;

proc reg data=bootsamples plot=none outest=myestimates noprint;
  by replicate;
  model lnbox = lnbudget rrating;
run;

proc means data=myestimates;
run;
