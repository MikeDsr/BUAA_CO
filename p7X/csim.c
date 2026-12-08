#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void usage() {
    printf("Usage: ./csim -s <num> -E <num> -b <num> -t <file>\n");
    printf("Options:\n");
    printf("  -s <num>   Number of set index bits.\n");
    printf("  -E <num>   Number of lines per set.\n");
    printf("  -b <num>   Number of block offset bits.\n");
    printf("  -t <file>  Trace file.\n");
    printf("\n");
    printf("Examples:\n");
    printf("  linux>  ./csim -s 4 -E 1 -b 4 -t traces/yi.trace\n");
}

int parse_cmd(int args, char **argv, int *s, int *E, int *b, char *filename) {
    int flag[4] = {0};
    int flag_num = 4;

    for (int i = 0; i < args; i++) {
        char *str = argv[i];
        if (str[0] == '-') {
            if (str[1] == 's' && i < args) {
                i++;
                sscanf(argv[i], "%d", s);
                flag[0] = 1;
            } else if (str[1] == 'E' && i < args) {
                i++;
                sscanf(argv[i], "%d", E);
                flag[1] = 1;
            } else if (str[1] == 'b' && i < args) {
                i++;
                sscanf(argv[i], "%d", b);
                flag[2] = 1;
            } else if (str[1] == 't' && i < args) {
                i++;
                sscanf(argv[i], "%s", filename);
                flag[3] = 1;
            }
        }
    }
    for (int i = 0; i < flag_num; i++) {
        if (flag[i] == 0) {
            printf("./csim: Missing required command line argument\n");
            usage();
            return 1;
        }
    }
    return 0;
}

void printSummary(int hits, int misses, int evictions) {
    printf("hits:%d misses:%d evictions:%d\n", hits, misses, evictions);
}

int readline(FILE *trace, char *op, unsigned long long *address, int *request_length) {
    char str[30];
    if (fgets(str, 30, trace) == NULL) {
        return -1;
    }
    sscanf(str, " %c %llx,%d", op, address, request_length);

    return 0;
}

#pragma region Structures-And-Functions

/* ======================= My ======================= */

/* 调试开关：改成 1 逐条打印 "L 10,1 miss eviction" */
#define VERBOSE 0

typedef unsigned long long u64;

/* 替换策略*/
typedef enum { POLICY_LRU, POLICY_FIFO, POLICY_LFU } policy_t;

typedef struct {
    int valid;          /* 有效位 */
    int dirty;          /* 脏位：写回(write-back)策略才用得到，先留着 */
    u64 tag;            /* 标记 */
    u64 last_used;      /* LRU：最近一次被访问的时间戳 */
    u64 load_time;      /* FIFO：被装入的时间戳 */
    u64 use_count;      /* LFU：被访问的次数 */
} line_t;

typedef struct {
    int s, E, b;        /* 索引位数、路数、块内偏移位数 */
    int S;              /* 组数 = 2^s */
    policy_t policy;    /* 替换策略 */
    int write_allocate; /* 1: 写缺失时把块调入（本实验默认）；0: 写缺失直接写主存，不调入 */
    line_t *lines;      /* S*E 个行连续存放，第 set 组第 way 路 = lines[set*E + way] */
    u64 clock;          /* 全局“时间”，每次访问 +1 */
    int hits, misses, evictions;
} cache_t;

/* 一次访问的结果 */
typedef struct {
    int hit;            /* 1 命中 */
    int evicted;        /* 1 发生了逐出 */
    int bypass;         /* 1 写缺失但不分配（no-write-allocate） */
    u64 victim_addr;    /* 被逐出那一块的起始地址（evicted 为 1 时有效） */
    int victim_dirty;   /* 被逐出那一块是不是脏块（evicted 为 1 时有效） */
} result_t;

/* ---------- 地址拆分 ---------- */
/* 地址 = | tag | index(s 位) | offset(b 位) | */
static u64 get_index(const cache_t *c, u64 addr) {
    return (addr >> c->b) & ((1ULL << c->s) - 1);
}
static u64 get_tag(const cache_t *c, u64 addr) {
    return addr >> (c->s + c->b);
}

/* ---------- 创建与销毁 ---------- */
cache_t *cache_create(int s, int E, int b, policy_t policy, int write_allocate) {
    cache_t *c = (cache_t *)malloc(sizeof(cache_t));
    c->s = s;
    c->E = E;
    c->b = b;
    c->S = 1 << s;
    c->policy = policy;
    c->write_allocate = write_allocate;
    c->lines = (line_t *)calloc((size_t)c->S * E, sizeof(line_t)); /* calloc 会清零：valid 全是 0 */
    c->clock = 0;
    c->hits = c->misses = c->evictions = 0;
    return c;
}

void cache_destroy(cache_t *c) {
    free(c->lines);
    free(c);
}

/* ---------- 在组内查找 ---------- */
/* 返回命中的路号，没找到返回 -1 */
static int find_way(cache_t *c, line_t *set, u64 tag) {
    for (int i = 0; i < c->E; i++) {
        if (set[i].valid && set[i].tag == tag) {
            return i;
        }
    }
    return -1;
}

static int choose_victim(cache_t *c, line_t *set, int *need_evict) {
    for (int i = 0; i < c->E; i++) {
        if (!set[i].valid) {
            *need_evict = 0;
            return i;
        }
    }
    *need_evict = 1;
    int v = 0;
    for (int i = 1; i < c->E; i++) {
        switch (c->policy) {
        case POLICY_LRU:   /* 最久没被用过的 */
            if (set[i].last_used < set[v].last_used) v = i;
            break;
        case POLICY_FIFO:  /* 最早进来的 */
            if (set[i].load_time < set[v].load_time) v = i;
            break;
        case POLICY_LFU:   /* 次数最少的；次数相同时按 LRU 打破平局 */
            if (set[i].use_count < set[v].use_count ||
                (set[i].use_count == set[v].use_count && set[i].last_used < set[v].last_used)) v = i;
            break;
        }
    }
    return v;
}

/* ---------- 核心：访问一次 cache ---------- */
result_t cache_access(cache_t *c, u64 addr, int is_write) {
    result_t r = {0};
    u64 idx = get_index(c, addr);
    u64 tag = get_tag(c, addr);
    line_t *set = c->lines + idx * c->E;   /* 指向这一组的第 0 路 */

    c->clock++;

    int way = find_way(c, set, tag);
    if (way != -1) {                        /* 命中 */
        r.hit = 1;
        c->hits++;
        set[way].last_used = c->clock;
        set[way].use_count++;
        if (is_write) set[way].dirty = 1;
        return r;
    }

    c->misses++;                            /* 缺失 */
    if (is_write && !c->write_allocate) {   /* 写不分配：不调入 cache */
        r.bypass = 1;
        return r;
    }

    int need_evict;
    way = choose_victim(c, set, &need_evict);
    if (need_evict) {
        r.evicted = 1;
        c->evictions++;
        r.victim_addr = ((set[way].tag << c->s) | idx) << c->b;
        r.victim_dirty = set[way].dirty;
        /* 写回策略的话，这里 if (set[way].dirty) 就要统计一次写回 */
    }
    set[way].valid = 1;
    set[way].dirty = is_write;
    set[way].tag = tag;
    set[way].last_used = c->clock;
    set[way].load_time = c->clock;
    set[way].use_count = 1;
    return r;
}

/* ======== 工具函数 ======== */

/* 在不在：只看，不计数、不装入。在返回 1，不在返回 0 */
int contains(cache_t *c, u64 addr) {
    line_t *set = c->lines + get_index(c, addr) * c->E;
    return find_way(c, set, get_tag(c, addr)) != -1;
}

/* 作废一块：在就作废并返回 1，不在返回 0 */
int invalidate(cache_t *c, u64 addr) {
    line_t *set = c->lines + get_index(c, addr) * c->E;
    int w = find_way(c, set, get_tag(c, addr));
    if (w == -1) return 0;
    set[w].valid = 0;
    return 1;
}

/* 跨块访问：[addr, addr+size) 涉及的每一块各访问一次 */
void access_range(cache_t *c, u64 addr, int size, int is_write) {
    u64 first = addr >> c->b;
    u64 last = (addr + size - 1) >> c->b;
    for (u64 k = first; k <= last; k++) {
        cache_access(c, k << c->b, is_write);
    }
}

/* 数一数现在有多少个脏块 */
int count_dirty(cache_t *c) {
    int n = 0;
    for (int i = 0; i < c->S * c->E; i++) {
        if (c->lines[i].valid && c->lines[i].dirty) n++;
    }
    return n;
}

void print_result(result_t r) {
    if (r.hit) printf(" hit");
    else {
        printf(" miss");
        if (r.evicted) printf(" eviction");
    }
}

#pragma endregion

int main(int args, char **argv) {

#pragma region Parse
    int s, E, b;
    char filename[1024];
    if (parse_cmd(args, argv, &s, &E, &b, filename) != 0) {
        return 0;
    }
#pragma endregion

#pragma region Cache-Init
    cache_t *dcache = cache_create(s, E, b, POLICY_LRU, 1);
#pragma endregion

#pragma region Handle-Trace
    FILE *trace = fopen(filename, "r");
    if (trace == NULL) {
        printf("cannot open %s\n", filename);
        return 0;
    }
    char op = 0;
    unsigned long long address = 0;
    int request_length;

    while (1) {
        if (readline(trace, &op, &address, &request_length) == -1) break;

        result_t r1, r2;
        switch (op) {
        case 'L':
            r1 = cache_access(dcache, address, 0);
            if (VERBOSE) { printf("L %llx,%d", address, request_length); print_result(r1); printf("\n"); }
            break;
        case 'S':
            r1 = cache_access(dcache, address, 1);
            if (VERBOSE) { printf("S %llx,%d", address, request_length); print_result(r1); printf("\n"); }
            break;
        case 'M':                                  /* 先读后写 = 两次访问 */
            r1 = cache_access(dcache, address, 0);
            r2 = cache_access(dcache, address, 1);
            if (VERBOSE) { printf("M %llx,%d", address, request_length); print_result(r1); print_result(r2); printf("\n"); }
            break;
        case 'I':                                  /* 指令：忽略 */
        case 0:                                    /* 还没读到过任何有效行：忽略 */
            break;
        default: 
            r1 = cache_access(dcache, address, 0);
            break;
        }
    }
    fclose(trace);
#pragma endregion

    printSummary(dcache->hits, dcache->misses, dcache->evictions);
    cache_destroy(dcache);
    return 0;
}
