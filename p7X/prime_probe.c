#include "libcsim.h"

#include <stdio.h>

static void print_victim_addr(usize victim_addr) {
    printf("%016zx\n", victim_addr);
}

int main() {
    struct cache_config_t config;
    init_cache(&config, PRIME_PROBE);

    // Example Code for `get_potential_list'
    usize length;
    usize *potential = get_potential_list(&length);

    int s = config.index_bit;
    int b = config.block_bit;
    int E = config.way_count;
    usize mask = ((usize)1 << s) - 1;
    int cnt[length];
    for (usize i = 0; i < length; i++) {
        cnt[i] = 0;
    }

    for (int r = 0; r < 200; r++) {
        for (usize i = 0; i < length; i++) {
            usize tag = potential[i] >> (s + b);
            usize set = (potential[i] >> b) & mask;
            for (int k = 0; k < E; k++) {
                access_addr(((tag ^ (usize)(k + 1)) << (s + b)) | (set << b));
            }
        }
        preform_wait_access();
        for (usize i = 0; i < length; i++) {
            usize tag = potential[i] >> (s + b);
            usize set = (potential[i] >> b) & mask;
            int touched = 0;
            for (int k = 0; k < E; k++) {
                if (access_addr(((tag ^ (usize)(k + 1)) << (s + b)) | (set << b)) != TIME_HIT) {
                    touched = 1;
                }
            }
            cnt[i] += touched;
        }
    }

    usize best = 0;
    for (usize i = 1; i < length; i++) {
        if (cnt[i] > cnt[best]) {
            best = i;
        }
    }

    print_victim_addr(potential[best]);
    free_cache();
}
