#!/usr/bin/env bash
set -eu
cd ../work
printf 'example.org\nexample.org\n' > hosts.txt
./cli.exe
for mode in {1..9}; do ./cli.exe "-$mode" --debug-exit; done
./cli.exe -p -q -r -s -a -m -f 2 -k 2 -n -e 2 -w --port 8443 --ip-id 11 \
    --dns-addr 192.0.2.1 --dns-port 5353 --dnsv6-addr 2001:db8::1 --dnsv6-port 5353 \
    --dns-verb --blacklist hosts.txt --allow-no-sni --frag-by-sni --set-ttl 3 \
    --min-ttl 2 --wrong-chksum --wrong-seq --native-frag --reverse-frag \
    --max-payload=1200 --fake-from-hex 01 --fake-with-sni example.org \
    --fake-gen 1 --fake-resend 2 --debug-exit
./cli.exe --auto-ttl --max-payload --debug-exit
if ./cli.exe --auto-ttl=-; then exit 1; fi
if ./cli.exe --port 70000; then exit 1; fi
if ./cli.exe --blacklist missing-file; then exit 1; fi
echo 'CLI smoke tests passed'
