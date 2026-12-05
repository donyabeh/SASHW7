*1a;
/* sample MEPS fixed-width records written to a temp file so the script's own INPUT runs as written */
filename MEPSfile temp;
data _null_;
	file MEPSfile;
	do i = 1 to 24;
		id = put(1000000000 + i, 10.);
		age = 15 + mod(i*7, 60);
		sex = 1 + mod(i, 2);
		smk = 1 + mod(i, 4);
		exp = round(mod(i*i*263, 9000));
		put @11 id $10. @182 age z2. @192 sex 1. @635 smk z2. @2703 exp z7.;
	end;
run;

data meps2020;
	infile MEPSfile;
	input dupersID $ 11-20 age20x 182-183 sex 192 oftsmk53 635-636 totexp20 2703-2709;
run;

data mepsUse;
  set meps2020;
  
  if age20x >= 18 and oftsmk53 >= 1;
  
  currSmoke = 0;
  if oftsmk53 in (1,2) then currSmoke = 1;
  
  if      18 <= age20x <= 34 then ageGrp = 1;
  else if 35 <= age20x <= 64 then ageGrp = 2;
  else if       age20x >= 65 then ageGrp = 3;
  
  if          totexp20  =    0 then expGrp = 1;
  else if 0 < totexp20 <= 1000 then expGrp = 2;
  else if     totexp20 >  1000 then expGrp = 3;
  
  if         0    <= totexp20 <= 224     then expQuartile = 1;
  else if  224    <  totexp20 <= 1546    then expQuartile = 2;
  else if 1546    <  totexp20 <= 5740.50 then expQuartile = 3;
  else if 5740.50 <  totexp20            then expQuartile = 4;
run;

*1b;
proc format;
	value quartile 1 = '1st Quartile'
	               2 = '2nd Quartile'
	               3 = '3rd Quartile'
	               4 = '4th Quartile';
	value age 1 = '18-34'
	          2 = '35-64'
	          3 = '65+';
	value gender 1 = 'Male'
	             2 = 'Female';
	value smoker 0 = 'Non-smoker'
	             1 = 'Smoker';
run;
	             
proc sgplot data = mepsUse pctlevel=group;
	vbar sex / stat=percent group=expQuartile;
	title justify=left 'Level of Medical Expenditures by Sex';
	xaxis label='Sex';
	yaxis label='% within Sex';
	format sex gender. expQuartile quartile.;
	keylegend / title='Expenditures';
run;

proc sgplot data = mepsUse pctlevel=group;
	vbar ageGrp / stat=percent group=expQuartile;
	title justify=left 'Level of Medical Expenditures by Age Group';
	xaxis label='Age Group';
	yaxis label='% within Age Group';
	format ageGrp age. expQuartile quartile.;
	keylegend / title='Expenditures';
run;

proc sgplot data = mepsUse pctlevel=group;
	vbar currSmoke / stat=percent group=expQuartile;
	title justify=left 'Level of Medical Expenditures by Smoking Status';
	xaxis label='Smoking Status';
	yaxis label='% within Smoking Status';
	format currSmoke smoker. expQuartile quartile.;
	keylegend / title='Expenditures';
run;

*1c;
proc freq data = mepsUse;
	tables sex*expQuartile;
run;

proc freq data = mepsUse;
	tables ageGrp*expQuartile;
run;

proc freq data = mepsUse;
	tables currSmoke*expQuartile;
run;
*The different colored areas in the graph above frequencies are row percents, as given in my proc freq outputs;

