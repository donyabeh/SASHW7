*1a;
data hallCandies;
	infile datalines dlm = ',' dsd firstobs = 2;
	input id $ age costume M_and_Ms Three_Musketeers Milky_Way Snickers Twizzlers Laffy_Taffy Mars Reeses
	Swedish_Fish Gobstoppers Milk_Duds Tootsie_Rolls Kit_Kat Starburst Butterfinger;
datalines;
id,age,costume,M_and_Ms,Three_Musketeers,Milky_Way,Snickers,Twizzlers,Laffy_Taffy,Mars,Reeses,Swedish_Fish,Gobstoppers,Milk_Duds,Tootsie_Rolls,Kit_Kat,Starburst,Butterfinger
P01,17,2,3,5,0,0,4,0,2,4,0,4,1,0,0,3,3
P02,7,3,0,4,3,0,4,0,1,5,5,4,0,4,4,3,0
P03,12,0,4,1,2,3,1,4,0,4,2,4,5,1,0,4,4
P04,12,5,0,4,5,0,4,0,4,1,3,5,4,3,2,3,4
P05,25,5,2,1,1,5,1,0,4,2,4,3,2,5,3,2,4
P06,7,1,4,3,1,2,1,3,3,0,5,0,4,4,2,2,5
P07,17,9,3,4,3,0,0,2,3,5,5,0,0,5,5,2,5
P08,6,10,3,2,5,3,5,2,0,3,2,1,4,0,3,0,1
P09,14,2,5,1,3,3,3,0,1,3,3,4,2,1,3,4,2
P10,19,5,5,3,1,1,0,1,1,1,5,1,0,3,4,1,2
P11,14,0,1,3,4,2,4,4,2,1,5,4,4,5,5,5,0
P12,25,10,4,3,3,3,3,0,3,5,3,0,1,0,1,3,1
P13,7,5,4,0,0,0,4,1,4,0,2,4,0,0,1,4,3
P14,9,10,2,2,4,2,3,0,0,3,3,3,3,2,0,1,0
P15,17,4,3,5,1,4,0,1,4,2,1,5,4,0,4,2,5
P16,7,4,4,2,1,2,1,4,4,4,2,5,1,4,1,1,3
P17,12,3,4,3,2,5,0,0,2,3,2,1,5,4,2,3,5
P18,17,5,0,1,0,1,3,1,2,1,3,4,4,0,3,5,2
P19,7,10,0,3,5,1,3,1,3,5,2,0,5,3,3,3,5
P20,7,2,1,1,0,1,4,3,5,1,4,4,3,5,2,1,4
;
run;

*1b;
proc means data = hallCandies;
	var age costume;
run;

*1c;
proc means noprint data = hallCandies;
	var costume;
	output out = costumeSummary mean(costume) = costume_mean;
run;

data recoded_candies (drop=_type_ _freq_);
	if _N_ = 1 then set costumeSummary;
	set hallCandies;
	tot_candy = sum(of M_and_Ms -- Butterfinger);
	avg_candy = mean(of M_and_Ms -- Butterfinger);
	if age >= 0 and age <= 5 then ageGrp = 1;
	else if 5 < age <= 10 then ageGrp = 2;
	else if 10 < age <= 15 then ageGrp = 3;
	else if 15 < age <=20 then ageGrp = 4;
	else if age > 20 then ageGrp = 5;
	if costume > costume_mean then costume_abv_avg = 1;
	else costume_abv_avg = 0;
run;

*1d;
proc freq data = recoded_candies;
	tables ageGrp costume_abv_avg;
run;

*1e;
proc format;
	value age 1 = '0-5'
	          2 = '6-10'
	          3 = '11-15'
	          4 = '16-20'
	          5 = '21+';
	 value costume 1 = 'Above Average'
	               0 = 'Below Average';
run;

ods noptitle;
proc means data = recoded_candies nonobs maxdec=2;
	var tot_candy;
	class ageGrp;
	title 'Descriptive Statistics for Total Candy by Age Group';
	label tot_candy = '(Total Candy)';
	label ageGrp = 'Age Group';
	format ageGrp age.;
run;

ods noptitle;
proc means data = recoded_candies nonobs maxdec=2;
	var tot_candy;
	class costume_abv_avg;
	title 'Descriptive Statistics for Total Candy by Costume';
	label tot_candy = '(Total Candy)';
	label costume_abv_avg = 'Costume';
	format costume_abv_avg costume.;
run;

*1f;
proc sort data = recoded_candies;
	by id;
run;

proc transpose data = recoded_candies out = new_candies (rename=(_name_=brand col1=count));
	by id;
	var M_and_Ms -- Butterfinger;
run;

proc print data = new_candies;
run;

*1g; *come back to this, maximum candies doesn't match the actual max from previous data set;
proc means data = new_candies;
	by id;
	var count;
run;

