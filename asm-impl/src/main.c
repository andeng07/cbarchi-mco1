#include "loader.c"
#include "model.c"
#include <inttypes.h>
#include <stddef.h>
#include <stdint.h>

extern void process(const receipt_t receipts[], const uint32_t totalSize,
                    uint64_t dailyRevenue[], uint64_t weeklyRevenue[],
                    uint64_t monthlyRevenue[], uint64_t quarterlyRevenue[],
                    uint64_t yearlyRevenue[]);

int main() {
  receipt_list_t receipt_list;
  revenue_t revenue;

  load("test.txt", &receipt_list, &revenue);

  for (uint32_t i = 0; i < receipt_list.count; i++) {
    receipt_t receipt = receipt_list.data[i];

    printf("%d-%d-%d,%02d.%02d\n", receipt.date.year, receipt.date.month,
           receipt.date.day, receipt.price / 100, receipt.price % 100);
  }

  process(receipt_list.data, receipt_list.count, revenue.daily, revenue.weekly, revenue.monthly, revenue.quarterly, revenue.yearly);

  return 0;
}
