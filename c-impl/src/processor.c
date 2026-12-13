#pragma once

#include <stdio.h>
#include "model.c"
#include <stdlib.h>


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
		weekEnd =7; 
	}
				
	week = (dayOfYear(year,month,day) - weekEnd+10) / 7; 
		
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
	long long d = 0;
	long long y = 0;
	long long m = 0;
	long long q = 0;
	long long w = 0;
	int didDayChange = 0;

	for(i = 0; i < receipt_list->count; i++){
		uint32_t price = receipt_list->data[i].price;
		int currentYear  = receipt_list->data[i].date.year;
		int currentMonth = receipt_list->data[i].date.month;
		int currentDay   = receipt_list->data[i].date.day;
		didDayChange = 0;

		if(i == 0){
			revenue->daily[0] = 0;
			revenue->yearly[0] = 0;
			revenue->monthly[0] = 0;
			revenue->quarterly[0] = 0;
			revenue->weekly[0] = 0;
		}else{
			int previousYear  = receipt_list->data[i-1].date.year;
			int previousMonth = receipt_list->data[i-1].date.month;
			int previousDay   = receipt_list->data[i-1].date.day;

			if(currentDay != previousDay || currentMonth != previousMonth || currentYear != previousYear){
				didDayChange = 1;
				d++;
				revenue->daily[d] = 0;
			}

			if(didDayChange){
				if(currentYear != previousYear || isoWeekFormula(currentYear, currentMonth, currentDay) != isoWeekFormula(previousYear, previousMonth, previousDay)){
					w++;
					revenue->weekly[w] = 0;
				}
			}

			if(currentYear != previousYear){
				y++;
				revenue->yearly[y] = 0;
			}

			if(currentMonth != previousMonth || currentYear != previousYear){
				m++;
				revenue->monthly[m] = 0;
			}

			if((currentMonth - 1) / 3 != (previousMonth - 1) / 3 || currentYear != previousYear){
				q++;
				revenue->quarterly[q] = 0;
			}
		}

		revenue->daily[d] += price;
		revenue->yearly[y] += price;
		revenue->monthly[m] += price;
		revenue->quarterly[q] += price;
		revenue->weekly[w] += price;
	}
}

