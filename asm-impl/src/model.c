
#pragma once

#include <stdint.h>

typedef struct {
    uint16_t year;
    uint8_t month;
    uint8_t day;
} date_t;

typedef struct {
    uint32_t price;
    date_t date;
} receipt_t;

typedef struct {
    uint32_t count;
    receipt_t *data;
} receipt_list_t;

typedef struct {
    uint64_t *daily;
    uint64_t *weekly;
    uint64_t *monthly;
    uint64_t *quarterly;
    uint64_t *yearly;

    uint32_t daily_count;
    uint32_t weekly_count;
    uint32_t monthly_count;
    uint32_t quarterly_count;
    uint32_t yearly_count;
} revenue_t;

