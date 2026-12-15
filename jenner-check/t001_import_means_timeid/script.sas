/** "Final Project DSCI 5340- Predictive Analytics and Business Forecasting"**/

Title "Traffic Volume Prediction On Metro Interstate I-94";

/* sample rows standing in for Metro_Interstate_Traffic_Volume.csv: 6 days of hourly readings */
data WORK.IMPORT;
	do d = 0 to 5;
		do h = 0 to 15;
			date_time = dhms('01OCT2016'd + d, h, 0, 0);
			traffic_volume = round(3200 + 1500*sin((h-4)/16*2*constant('pi')) + 40*d);
			clouds_all = mod(d*17 + h*7, 100);
			rain_1h = ifn(mod(d+h,9)=0, 0.25, 0);
			snow_1h = 0;
			temp = round(285 + 4*sin(h/16*2*constant('pi')) - d, 0.01);
			output;
		end;
	end;
	format date_time datetime20.;
	drop d h;
run;

/**Display the contents of data set **/
PROC CONTENTS DATA=WORK.IMPORT; RUN;

/**Extracting date from dateTime variable and creating a new variable for date **/
data WORK.IMPORT;
set WORK.IMPORT;
date1 = datepart(date_time);
format date1 date9.;
run;

/**Converting all hourly observations to daily observations by Calculating 
average of all numeric variables**/  
proc MEANS data=WORK.IMPORT MEAN noprint;
class date1;
var traffic_volume clouds_all rain_1h snow_1h temp ;
Output Out=DailyAvgTraffic(drop = _type_ _freq_) mean= /autoname autolabel;
run;

/** deleting first observation**/
data DailyAvgTraffic;
set DailyAvgTraffic;
IF _N_ = 1 THEN DELETE;
run;

proc TIMEID data=DailyAvgTraffic outintervaldetails=outint print=values;
id date1 interval=day;
ods output Decomposition = decomp;
run;

/** Line plot visualization of original data **/
Title "Time Series Plot ";
proc sgplot  data=DailyAvgTraffic;
series x=date1 y=traffic_volume_Mean;
run;
