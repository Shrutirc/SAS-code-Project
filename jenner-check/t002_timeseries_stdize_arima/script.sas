/** "Final Project DSCI 5340- Predictive Analytics and Business Forecasting"**/

Title "Traffic Volume Prediction On Metro Interstate I-94";

/* sample daily averages standing in for the DailyAvgTraffic table; a few days are absent, as in the original data */
data DailyAvgTraffic;
	do i = 0 to 89;
		if mod(i,23) ne 11 then do;
			date1 = '01JUL2017'd + i;
			traffic_volume_Mean = round(3300 + 450*sin(i/7*2*constant('pi')) + 12*sin(i*1.3) + 3*i);
			clouds_all_Mean = round(50 + 30*sin(i*0.9), 0.01);
			rain_1h_Mean = round(abs(0.05*sin(i*2.1)), 0.0001);
			snow_1h_Mean = 0;
			temp_Mean = round(290 + 5*sin(i/30) + 1.5*sin(i*1.7), 0.01);
			output;
		end;
	end;
	format date1 date9.;
	drop i;
run;

proc timeseries data=DailyAvgTraffic out=DailyAvgTrafficWithMissingValues;
id date1 interval=day;
var traffic_volume_Mean clouds_all_Mean rain_1h_Mean snow_1h_Mean temp_Mean;
run;

/** Imputing the missing values with mean**/
proc stdize data=DailyAvgTrafficWithMissingValues out=DailyAvgTrafficVolComplete reponly method=mean;
var traffic_volume_Mean clouds_all_Mean rain_1h_Mean snow_1h_Mean temp_Mean;
run;

/*-- Seasonal Model/Trend Model for Traffic Volume Data --*/
proc arima data=DailyAvgTrafficVolComplete;            /** To check if there is short term (weekly) trend/seasonality **/
   identify var=traffic_volume_Mean nlag=28;
run;
