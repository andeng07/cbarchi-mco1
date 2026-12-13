#pragma once

#include <stdio.h>
#include "model.c"
#include <stdlib.h>


//typedef struct {
//    date_t date;
//    uint32_t price;
//} receipt_t;

void process(const receipt_list_t *receipt_list, revenue_t *revenue) {
	long long i = 0;
	long long d =0; //daily
	long long y = 0; //yearly
	long long m = 0;
	long long q = 0;
	
	//printf("%d", receipt_list->count);
	for(i=0; i< receipt_list -> count; i++){
		uint32_t  price = receipt_list->data[i].price;
		
		
		if(i==0){
			revenue->daily[0] = 0;
			revenue->yearly[0] = 0;
			revenue->monthly[0] = 0;
  			revenue->quarterly[0] = 0;

		}else{
			if(receipt_list->data[i].date.day != receipt_list->data[i-1].date.day || receipt_list->data[i].date.month != receipt_list->data[i-1].date.month || receipt_list->data[i].date.year != receipt_list->data[i-1].date.year){
				
				d++;
				revenue->daily[d] = 0;
			} //daily ko
			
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
		
		
		//printf("%d\n",revenue->daily[1]);
		
		//printf("%lld\n", receipt_list->data[i].price); //my price . DONT RUN
		
		
		
	}
	
	
  
}
