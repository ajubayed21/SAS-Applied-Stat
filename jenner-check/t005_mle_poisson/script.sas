/* mock data standing in for the repo's mle.csv (doctor-visit count data),
   matching its column layout: totchr docvis supp */
data a;
  input totchr docvis supp;
  datalines;
3 4 1
2 6 0
2 2 1
3 11 1
1 3 1
1 2 0
0 0 0
2 5 1
2 4 1
2 5 0
2 2 1
2 3 1
1 3 1
3 1 0
0 1 1
1 2 0
2 4 1
3 7 1
0 0 0
1 1 1
;
run;

proc print data=a(obs=15);
run;


PROC IML;
start main;

use a;
read all var {docvis} into y;
read all var {totchr supp} into x;

xvars = {totchr supp};
npar = ncol(xvars)+1; 
nobs = nrow(x);
x = j(nobs,1,1) || x;

xnames = {"Intercept"} || xvars;
parnames = xnames;

startval = j(1,npar,0);
opt = {1 3};
tc = {. . . 1e-8 . . 1e-15};
stg=1;
call nlpqn(rc,parm,"poisson",startval,opt,,tc);
call nlpfdd(mlik,grad,hessian,"poisson",parm);
stg=2;
call nlpfdd(f,deriv,crosspr,"poisson",parm,nobs);
covar = inv(hessian)*(crosspr)*inv(hessian);
stderr = sqrt((vecdiag(covar))<>1e-30);
tstat = parm/ stderr;
coeff = parm || stderr || tstat;
info = nobs // npar // mlik;
rowinfo={'# OBSERVATIONS' '# PARAMETERS' 'LOG LIKELIHOOD'};
estcol ={'ESTIMATE' 'STD ERR' 'T-STAT'};
mattrib info rowname=rowinfo label={" "};
mattrib coeff rowname=parnames colname=estcol label={" "};
print / "POISSON MODEL";
print info;
print coeff;



finish main;


start poisson(parm) global(y,x,nobs,npar,stg);
	theta=exp((x*parm`)><100);
	liki = y#log(theta<>1e-30) - lgamma(y+1) - theta;
	lik = sum(liki);
	if stg=1 then return(lik); else return(liki);
finish poisson;


run main;
quit;
