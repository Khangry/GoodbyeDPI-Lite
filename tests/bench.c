/* Synthetic, driver-free timing of the tracker only. */
#include <windows.h>
#include <stdio.h>
#include <assert.h>
#include "ttltrack.h"

int main(void) {
    LARGE_INTEGER start, end, freq;
    uint32_t src[4] = {1,2,3,4}, dst[4] = {5,6,7,8};
    tcp_conntrack_info_t info;
    QueryPerformanceFrequency(&freq);
    for (int duplicates = 0; duplicates <= 8; duplicates += 8) {
        QueryPerformanceCounter(&start);
        for (int i = 0; i < 200000; ++i) {
            uint8_t v6 = (uint8_t)(i & 1);
            src[0] = (uint32_t)i;
            assert(tcp_handle_incoming(src, dst, 443, 5000, v6, 50));
            for (int j = 0; j < duplicates; ++j)
                assert(!tcp_handle_incoming(src, dst, 443, 5000, v6, 51));
            assert(tcp_handle_outgoing(dst, src, 5000, 443, &info, v6));
            assert(info.ttl == 50);
        }
        QueryPerformanceCounter(&end);
        printf("%d %.3f\n", duplicates, 1000.0 * (double)(end.QuadPart - start.QuadPart) / (double)freq.QuadPart);
    }
    return 0;
}
