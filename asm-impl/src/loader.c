
#include "model.c"
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static void *allocate_array(uint32_t count, size_t element_size) {
  if (count == 0 || element_size == 0 ||
      count > SIZE_MAX / element_size)
    return NULL;

  return calloc(count, element_size);
}

int load(const char *file_name, receipt_list_t *receipt_list,
         revenue_t *revenue) {
  if (file_name == NULL || receipt_list == NULL || revenue == NULL)
    return 0;

  *receipt_list = (receipt_list_t){0};
  *revenue = (revenue_t){0};

  uint32_t daily_count = 0;
  uint32_t weekly_count = 0;
  uint32_t monthly_count = 0;
  uint32_t quarterly_count = 0;
  uint32_t yearly_count = 0;

  FILE *data_file = fopen(file_name, "r");

  if (data_file == NULL)
    return 0;

  if (fscanf(data_file, "%" SCNu32, &receipt_list->count) != 1 ||
      fscanf(data_file, "%" SCNu32, &daily_count) != 1 ||
      fscanf(data_file, "%" SCNu32, &weekly_count) != 1 ||
      fscanf(data_file, "%" SCNu32, &monthly_count) != 1 ||
      fscanf(data_file, "%" SCNu32, &quarterly_count) != 1 ||
      fscanf(data_file, "%" SCNu32, &yearly_count) != 1)
    goto cleanup;

  receipt_list->data = allocate_array(
      receipt_list->count,
      sizeof(*receipt_list->data)
  );

  if (receipt_list->count > 0 && receipt_list->data == NULL)
    goto cleanup;

  for (uint32_t i = 0; i < receipt_list->count; i++) {
    receipt_t *receipt = &receipt_list->data[i];

    if (fscanf(data_file,
               "%" SCNu16 "-%" SCNu8 "-%" SCNu8 ",%" SCNu32,
               &receipt->date.year,
               &receipt->date.month,
               &receipt->date.day,
               &receipt->price) != 4)
      goto cleanup;
  }

  revenue->daily = allocate_array(daily_count, sizeof(*revenue->daily));
  revenue->weekly = allocate_array(weekly_count, sizeof(*revenue->weekly));
  revenue->monthly = allocate_array(monthly_count, sizeof(*revenue->monthly));
  revenue->quarterly = allocate_array(quarterly_count, sizeof(*revenue->quarterly));
  revenue->yearly = allocate_array(yearly_count, sizeof(*revenue->yearly));

  if ((daily_count && !revenue->daily) ||
      (weekly_count && !revenue->weekly) ||
      (monthly_count && !revenue->monthly) ||
      (quarterly_count && !revenue->quarterly) ||
      (yearly_count && !revenue->yearly))
    goto cleanup;

  revenue->daily_count = daily_count;
  revenue->weekly_count = weekly_count;
  revenue->monthly_count = monthly_count;
  revenue->quarterly_count = quarterly_count;
  revenue->yearly_count = yearly_count;

  fclose(data_file);
  return 1;

cleanup:
  free(receipt_list->data);

  free(revenue->daily);
  free(revenue->weekly);
  free(revenue->monthly);
  free(revenue->quarterly);
  free(revenue->yearly);

  *receipt_list = (receipt_list_t){0};
  *revenue = (revenue_t){0};

  fclose(data_file);
  return 0;
}

