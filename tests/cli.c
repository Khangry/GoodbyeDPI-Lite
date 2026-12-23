#include <stdio.h>
/* Validate actual filter syntax without opening the driver or flushing DNS. */
#include <ws2tcpip.h>
#include "windivert.h"
#include "../src/dnsredir.h"
static HANDLE validate(const char *filter) {
    const char *error = NULL;
    if (!WinDivertHelperCompileFilter(filter, WINDIVERT_LAYER_NETWORK, NULL, 0, &error, NULL)) {
        fprintf(stderr, "%s\n", error);
        exit(90);
    }
    return (HANDLE)1;
}
#define WinDivertOpen(filter, layer, priority, options) ((void)(options), validate(filter))
#define WinDivertShutdown(...) ((void)0)
#define WinDivertClose(...) ((void)0)
#define WinDivertRecv(...) (request_stop(), FALSE)
#define flush_dns_cache() ((void)0)
#define main lite_main
#include "../src/goodbyedpi.c"
#undef main
int main(int argc, char **argv) {
    return run_filters(argc, argv);
}
