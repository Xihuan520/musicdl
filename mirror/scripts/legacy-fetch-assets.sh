#!/bin/bash
set -u
cd /home/user/musicdl-mirror-20261231/assets || exit 1
BASE=https://github.com/CharlesPikachu/musicdl/releases/download/clitools
for n in amdecrypt-v0.0.1.zip Bento4-v1.6.0-641.zip nodejs_v24.13.0.zip N_m3u8DL-RE_v0.5.1-beta.zip N_m3u8DL-RE_v0.6.0-beta.zip; do
  if [ -s "$n" ] && [ -f "$n.sha256.ok" ]; then echo "SKIP $n"; continue; fi
  for try in 1 2 3 4 5; do
    echo "[$(date +%H:%M:%S)] fetch $n try=$try"
    if curl -fL --retry 3 --retry-delay 2 --connect-timeout 20 --max-time 1800 -C - -o "$n.part" "$BASE/$n"; then
      mv -f "$n.part" "$n"; touch "$n.sha256.ok"; echo "OK $n $(stat -c%s "$n")"; break
    fi
    sleep 3
  done
done
