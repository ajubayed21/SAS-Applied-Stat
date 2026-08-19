/* mock data standing in for the repo's health_insurance.sas7bdat MEPS extract,
   matching its column layout: famsize age educ health income female nonwhite insured employed */
data a;
  input famsize age educ health income female nonwhite insured employed;
  datalines;
3 34 12 4 42000 1 0 1 1
2 52 16 3 78000 0 1 1 1
5 29 10 2 21000 1 1 0 0
1 61 12 3 35000 0 0 1 1
4 45 14 5 55000 1 0 1 1
2 38 18 4 91000 0 1 1 1
6 23 9  2 15000 1 1 0 0
3 57 12 3 48000 0 0 1 1
2 41 16 4 67000 1 0 1 1
4 33 13 3 39000 0 1 0 1
1 49 12 2 28000 1 0 1 0
3 27 14 5 52000 0 1 1 1
5 62 10 2 22000 1 0 0 0
2 36 17 4 88000 0 0 1 1
4 44 12 3 41000 1 1 1 1
3 51 15 4 63000 0 0 1 1
2 25 12 5 31000 1 1 0 1
6 39 11 2 26000 0 0 0 0
1 58 16 3 71000 1 1 1 1
4 31 13 4 45000 0 0 1 1
;
run;

proc freq data=a;
table health;
table insured;
run;

proc sgplot data=a;
histogram health /binwidth=1;
density health;
run;

proc sgplot data=a;
scatter x=age y=income;
run;

proc means data=a maxdec=3;
class insured;
var health;
run;

proc means data=a maxdec=3;
class insured;
var health;
where female=1;
run;

proc means data=a maxdec=3;
class insured;
var health age female nonwhite educ employed income;
run;
