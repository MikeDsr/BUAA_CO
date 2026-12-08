#include "libcsim.h"

#include <stdio.h>

static void print_answer(int answer) {
    printf("%d\n", answer);
}

int main() {
    struct cache_config_t config;
    init_cache(&config, FLUSH_RELOAD);

    usize line = (usize)1 << config.block_bit;
    usize lines = ((usize)1 << config.index_bit) * (usize)config.way_count;
    usize per_round = lines < 256 ? lines : 256;
    usize rounds = 256 / per_round;
    usize evict_base = RELOAD_BASE + 256 * line;
    int answer = -1;

    for (usize r = 0; r < rounds && answer == -1; r++) {
        for (usize k = 0; k < lines; k++) {
            access_addr(evict_base + k * line);
        }
        preform_predict_access();
        for (usize k = 0; k < per_round; k++) {
            usize v = r * per_round + k;
            if (access_addr(RELOAD_BASE + v * line) == TIME_HIT) {
                answer = (int)v;
                break;
            }
        }
    }

    print_answer(answer);
    free_cache();
}
