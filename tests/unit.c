/* Offline tests. No service dispatcher or driver handles. */
#define main lite_entry
#include "../src/goodbyedpi.c"
#undef main
#include <assert.h>

int main(void) {
    char sni[] = {0,0,0,8,0,6,0,0,3,'a','.','b'};
    char *name, *header;
    unsigned len;
    for (unsigned i = 0; i < sizeof sni; ++i)
        assert(!extract_sni(sni, i, &name, &len));
    assert(extract_sni(sni, sizeof sni, &name, &len));
    assert(len == 3 && !memcmp(name, "a.b", 3));
    char http[] = "\r\nHost: a.b\r\n";
    assert(find_header_and_get_info(http, sizeof http - 1, "\r\nHost: ", &header, &name, &len));
    assert(len == 3 && !memcmp(name, "a.b", 3));
    assert(!find_header_and_get_info(http, sizeof http - 2, "\r\nHost: ", &header, &name, &len));
    assert(!blackwhitelist_check_hostname(NULL, 1));
    assert(!blackwhitelist_check_hostname("", 0));
    assert(!blackwhitelist_check_hostname("a", HOST_MAXLEN + 1));
    assert(fake_load_from_hex("xx") != 0);
    for (int i = 0; i < 30; ++i) assert(fake_load_from_hex("01") == 0);
    assert(fake_load_from_hex("01") != 0);
    uint32_t a[] = {1,2,3,4}, b[] = {5,6,7,8};
    tcp_conntrack_info_t tcp;
    conntrack_info_t dns;
    char query[16] = {0}, reply[16] = {0,0,(char)0x80};
    assert(!dns_is_dns_packet(query, 15, 1));
    for (uint8_t v6 = 0; v6 <= 1; ++v6) {
        assert(tcp_handle_incoming(a,b,443,5000,v6,50));
        assert(!tcp_handle_incoming(a,b,443,5000,v6,51));
        assert(!tcp_handle_outgoing(b,a,5000,443,&tcp,!v6));
        assert(tcp_handle_outgoing(b,a,5000,443,&tcp,v6));
        assert(tcp.ttl == 50 && tcp.srcip[3] == (v6 ? 4u : 0u));
        assert(!tcp_handle_outgoing(b,a,5000,443,&tcp,v6));
        assert(dns_handle_outgoing(a,5000,b,53,query,16,v6));
        assert(!dns_handle_outgoing(a,5000,b,53,query,16,v6));
        assert(dns_handle_incoming(a,5000,reply,16,&dns,v6));
        assert(dns.dstport == 53 && dns.dstip[3] == (v6 ? 8u : 0u));
        assert(!dns_handle_incoming(a,5000,reply,16,&dns,v6));
    }
    puts("Offline tests passed");
    return 0;
}
