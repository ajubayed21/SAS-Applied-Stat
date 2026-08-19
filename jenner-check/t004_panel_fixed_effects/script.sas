/* mock panel data standing in for the repo's fathers.csv,
   matching its column layout: id year steal female age black hisp msa work student dadgone */
data a;
  input id year steal female age black hisp msa work student dadgone;
  datalines;
1 1998 0 1 17 0 0 1 1 1 0
1 1999 1 1 18 0 0 1 1 1 0
1 2000 0 1 19 0 0 1 1 0 0
2 1998 0 0 16 0 1 1 0 1 1
2 1999 0 0 17 0 1 1 0 1 1
2 2000 0 0 18 0 1 1 1 1 1
3 1998 0 1 15 0 1 1 0 1 1
3 1999 1 1 16 0 1 1 1 1 1
3 2000 0 1 17 0 1 1 1 0 1
4 1998 0 0 18 1 0 0 1 0 0
4 1999 0 0 19 1 0 0 1 0 0
4 2000 1 0 20 1 0 0 1 0 0
5 1998 1 1 16 1 0 1 0 1 1
5 1999 0 1 17 1 0 1 0 1 1
5 2000 0 1 18 1 0 1 1 0 1
6 1998 0 0 17 0 0 0 1 1 0
6 1999 0 0 18 0 0 0 1 1 0
6 2000 0 0 19 0 0 0 1 0 0
;
run;

proc print data=a(obs=15);
run;

proc means data=a;
var steal dadgone age female black hisp msa work student;
run;


/* a simple regression, ignoring panel structure */

proc reg data=a plots=none;
model steal = dadgone age female black hisp msa work student;
run;


/* fixed effects regression */

proc panel data=a;
id id year;
model steal = dadgone age female black hisp msa work student / fixone;
run;


/* random effects regression */

proc panel data=a;
id id year;
model steal = dadgone age female black hisp msa work student / ranone;
run;


/* check within-person time variation of steal and dadgone */

proc means data=a mean;
var steal dadgone;
by id;
output out=groupmeans mean=stealmeans dadgonemeans;
run;

proc print data=groupmeans(obs=15);
run;

proc sort data=a;
by id year;
run;

data merged;
merge a groupmeans;
by id;
drop _TYPE_ _FREQ_;
run;

proc print data=merged(obs=15);
run;

data within;
set merged;
stealwithin = steal - stealmeans;
dadgonewithin = dadgone - dadgonemeans;
run;

proc means data=within;
run;



/* lagged dependent variable regression */

data b;
set a;
lagsteal = lag(steal);
if year=1998 then delete;
run;

proc print data=b(obs=15);
run;

proc reg data=b plots=none;
model steal = lagsteal dadgone age female black hisp msa work student;
run;
