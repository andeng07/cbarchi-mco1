#include <inttypes.h>
#include <stddef.h>
#include <stdint.h>
#include "loader.c"
#include "model.c"
#include "processor.c"

void process(const receipt_list_t *receipt_list, revenue_t *revenue);

int main() {
  receipt_list_t receipt_list;
  revenue_t revenue;

  load("test.txt", &receipt_list, &revenue);

  for (uint32_t i = 0; i < receipt_list.count; i++) {
    receipt_t receipt = receipt_list.data[i];

    printf("%d-%d-%d,%02d.%02d\n", receipt.date.year, receipt.date.month, receipt.date.day, receipt.price / 100, receipt.price % 100);
  }

  process(&receipt_list, &revenue);

  return 0;
}
