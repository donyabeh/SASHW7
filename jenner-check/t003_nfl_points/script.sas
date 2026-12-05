*2a;
/* sample season rows written to a temp file so the script's own INPUT runs as written */
filename nflFILE temp;
data _null_;
	file nflFILE;
	put 'Rk,Year,Tms,RshTD,RecTD,PR_TD,KR_TD,FblTD,IntTD,OthTD,AllTD,2PM,2PA,D2P,XPM,XPA,FGM,FGA,Sfty,Pts';
	put 'Rk,Year,Tms,RshTD,RecTD,PR_TD,KR_TD,FblTD,IntTD,OthTD,AllTD,2PM,2PA,D2P,XPM,XPA,FGM,FGA,Sfty,Pts';
	do i = 1 to 30;
		yr = 1993 + i;
		pts = round(19 + 3*sin(i/3) + i/20, 0.1);
		put i +(-1) ',' yr +(-1) ',30,2,2,0,0,0,0,0,4,0,0,0,3,3,1,1,0,' pts;
	end;
run;

data nfl;
	infile nflFILE dlm=',' dsd firstobs = 3;
	input Rk Year Tms RshTD RecTD PR_TD KR_TD FblTD IntTD OthTD AllTD twoPM twoPA D2P XPM XPA FGM FGA Sfty Pts;
run;

*2b;
proc means data = nfl;
	var Rk Tms Pts;
run;

*2c;
proc sgplot data = nfl;
	scatter x = Year y = Pts / markerattrs=(symbol=circlefilled color=grey);
	title1 justify=left 'Average points per team, per game';
	title2 justify=left 'NFL 1922-2022';
	xaxis values=(1920 to 2025 by 5) label='Year' valueattrs=(size=0.25 cm);
	yaxis values=(0 to 25 by 1) display =(nolabel) valueattrs=(size=0.25 cm);
run;

*2d;
data nfl_plot;
	set nfl;
	if Year = 2020 then is2020='2020';
	else is2020 = '';
run;

proc sgplot data = nfl_plot noborder;
	where 1970<= Year <= 2020;
	scatter x = Year y = Pts / markerattrs=(symbol=circlefilled color=grey) 
	datalabel = is2020 datalabelattrs=(color=red);
	title1 justify=left 'Average points per team, per game';
	xaxis display=(noline) values=(1970 to 2020 by 5) label='Year' valueattrs=(size=0.25 cm);
	yaxis grid display=(noline) values=(17 to 25 by 1) display =(nolabel) valueattrs=(size=0.25 cm);
run;
