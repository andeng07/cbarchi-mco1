#pragma once

#include <stdint.h>

typedef struct {
    uint16_t year;
    uint8_t month;
    uint8_t day;
} date_t;

typedef struct {
    date_t date;
    uint32_t price;
} receipt_t;

typedef struct {
    uint32_t count;
    receipt_t *data;
} receipt_list_t;

typedef struct {
    uint32_t *daily;
    uint32_t *weekly;
    uint32_t *monthly;
    uint32_t *quarterly;
    uint32_t *yearly;
} revenue_t;