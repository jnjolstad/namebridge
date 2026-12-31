#!/bin/sh
set -eu
blood build namebridge.main -o namebridge
./namebridge --help >/dev/null
./namebridge --help | grep -F "namebridge"
./namebridge mappings | grep -F "startsWith"
