#include <inttypes.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "loader.c"
#include "model.c"

extern void process(const receipt_t receipts[], const uint32_t totalSize,
                    uint64_t dailyRevenue[], uint64_t weeklyRevenue[],
                    uint64_t monthlyRevenue[], uint64_t quarterlyRevenue[],
                    uint64_t yearlyRevenue[]);

#ifdef _WIN32
  #include <windows.h>
  static double now_ms(void) {
    LARGE_INTEGER f, c;
    QueryPerformanceFrequency(&f);
    QueryPerformanceCounter(&c);
    return (double)c.QuadPart * 1000.0 / (double)f.QuadPart;
  }
#else
  #include <time.h>
  static double now_ms(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1000.0 + ts.tv_nsec / 1e6;
  }
#endif

#define WARMUP_RUNS 1
#define ITERATIONS  5

static void reset_revenue(revenue_t *r) {
  memset(r->daily,     0, r->daily_count     * sizeof(uint64_t));
  memset(r->weekly,    0, r->weekly_count    * sizeof(uint64_t));
  memset(r->monthly,   0, r->monthly_count   * sizeof(uint64_t));
  memset(r->quarterly, 0, r->quarterly_count * sizeof(uint64_t));
  memset(r->yearly,    0, r->yearly_count    * sizeof(uint64_t));
}

static void run_process(const receipt_list_t *l, revenue_t *r) {
  process(l->data, l->count, r->daily, r->weekly, r->monthly, r->quarterly,
          r->yearly);
}

static void print_time(const char *label, double total_ms) {
  printf("%s: %.3f ms", label, total_ms);
}

static int benchmark(const char *path) {
  const char *name = path;
  const char *slash1 = strrchr(path, '/');
  const char *slash2 = strrchr(path, '\\');
  if (slash1 && slash1 + 1 > name) name = slash1 + 1;
  if (slash2 && slash2 + 1 > name) name = slash2 + 1;

  receipt_list_t receipt_list;
  revenue_t revenue;

  double load_start = now_ms();
  int loaded = load(path, &receipt_list, &revenue);
  double load_ms = now_ms() - load_start;

  if (!loaded) {
    printf("Failed to load %s\n", path);
    return 1;
  }

  for (int i = 0; i < WARMUP_RUNS; i++) {
    reset_revenue(&revenue);
    run_process(&receipt_list, &revenue);
  }

  double sum_ms = 0.0, min_ms = 0.0, max_ms = 0.0;

  for (int i = 0; i < ITERATIONS; i++) {
    reset_revenue(&revenue);

    double start = now_ms();
    run_process(&receipt_list, &revenue);
    double t = now_ms() - start;

    sum_ms += t;
    if (i == 0 || t < min_ms) min_ms = t;
    if (i == 0 || t > max_ms) max_ms = t;
  }

  double avg_ms = sum_ms / ITERATIONS;

  printf("%s | ", name);
  print_time("Load", load_ms);
  printf(" | ");
  print_time("Compute Avg", avg_ms);
  printf(" | ");
  print_time("Compute Min", min_ms);
  printf(" | ");
  print_time("Compute Max", max_ms);
  printf("\n");

  free(receipt_list.data);
  free(revenue.daily);
  free(revenue.weekly);
  free(revenue.monthly);
  free(revenue.quarterly);
  free(revenue.yearly);
  return 0;
}

int main(int argc, char **argv) {
  const char *defaults[] = {"data/01_MILLION.txt", "data/05_MILLION.txt",
                            "data/10_MILLION.txt"};

  int status = 0;
  if (argc > 1) {
    for (int i = 1; i < argc; i++) status |= benchmark(argv[i]);
  } else {
    for (int i = 0; i < 3; i++) status |= benchmark(defaults[i]);
  }
  return status;
}

