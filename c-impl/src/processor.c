#pragma once

#include <stdio.h>
#include "model.c"
#include <stdlib.h>


//typedef struct {
//    date_t date;
//    uint32_t price;
//} receipt_t;

int dayOfWeek(int year, int month, int day) {         

	int t[] = {0,3,2,5,0,3,5,1,4,6,2,4};
	
  	if (month < 3){
  		year--;
	} 
	
  	return (year + year/4 - year/100 + year/400 + t[month-1] + day) % 7;
}

int years(int year){
	int result;
	result = (year+year/4 - year/100 + year/400) % 7;
	return result;
}

int isLeap(int year){
	if(year%4 == 0 && year % 100 != 0){
		return 1;
	}
	
	if(year%400 ==0){
		return 1;
	}
	
	return 0;
		
}


int dayOfYear(int year, int month, int day){
	int monthDay[] = {0,31,59,90,120,151,181,212,243,273,304,334}; 
	int result = monthDay[month-1] + day + (month>2 && isLeap(year));
	return result;
	
}


int weeksInYear(int year){
  	if (years(year) == 4 || years(year - 1) == 3){
  		return 53;
	}
  	return 52;
}

int isoWeekFormula(int year, int month, int day){
	
		int weekEnd = dayOfWeek(year, month, day);
		int week =0;
		int result =0;
		
				
		if(weekEnd == 0){
			weekEnd =7; //sunday
		}
				
		week = (dayOfYear(year,month,day) - weekEnd+10) / 7; //the full formula you see on google
		result = week;
				
		if (week<1){
			result = weeksInYear(year-1);
		}
				
		if(week> weeksInYear(year)){
			result = 1;
		}
				
		return result;
				
				
				
	}




void process(const receipt_list_t *receipt_list, revenue_t *revenue) {
	long long i = 0;
	long long d =0; //daily
	long long y = 0; //yearly
	long long m = 0;
	long long q = 0;
	long long w = 0;
	int didDayChange = 0; //0 false, 1 true yes
	
	//printf("%d", receipt_list->count);
	for(i=0; i< receipt_list -> count; i++){
		uint32_t  price = receipt_list->data[i].price;
		didDayChange = 0;
		
		
		if(i==0){
			revenue->daily[0] = 0;
			revenue->yearly[0] = 0;
			revenue->monthly[0] = 0;
  			revenue->quarterly[0] = 0;
  			revenue->weekly[0] = 0;

		}else{
			
			if(receipt_list->data[i].date.day != receipt_list->data[i-1].date.day || receipt_list->data[i].date.month != receipt_list->data[i-1].date.month || receipt_list->data[i].date.year != receipt_list->data[i-1].date.year){
				didDayChange = 1;
				d++;
				revenue->daily[d] = 0;
			} //daily ko
			
			if(didDayChange){
				//im tired of typing everything out
				int currentYear = receipt_list->data[i].date.year;
				int currentMonth = receipt_list->data[i].date.month;
				int currentDay = receipt_list->data[i].date.day;
				int lastYear = receipt_list->data[i-1].date.year;
				int lastMonth = receipt_list->data[i-1].date.month;
				int lastDay = receipt_list->data[i-1].date.day;
				
				if(currentYear != lastYear || isoWeekFormula(currentYear,currentMonth,currentDay) != isoWeekFormula(lastYear,lastMonth,lastDay)){
					w++;
					revenue->weekly[w] = 0;
				}
			}
			
		
			
			if(receipt_list->data[i].date.year != receipt_list->data[i-1].date.year){
				
				y++;
				revenue->yearly[y]=0;
			}// yearly
			
			if (receipt_list->data[i].date.month != receipt_list->data[i-1].date.month||receipt_list->data[i].date.year != receipt_list->data[i-1].date.year) {
  				m++;
  				revenue->monthly[m] = 0;
			}//monthy
			
			if ((receipt_list->data[i].date.month-1) / 3!= (receipt_list->data[i-1].date.month-1) / 3||receipt_list->data[i].date.year != receipt_list->data[i-1].date.year) {
  				q++;
  				revenue->quarterly[q] = 0;
			}//quartrety
			
			
		}
		
		revenue->daily[d] += price;
		revenue->yearly[y] += price;
		revenue->monthly[m] += price;
		revenue->quarterly[q] += price;
		revenue->weekly[w] += price;
		
		
		//printf("%d\n",revenue->daily[1]);
		
		//printf("%lld\n", receipt_list->data[i].price); //my price . DONT RUN
		
		
		
	}
	
	
  
}

