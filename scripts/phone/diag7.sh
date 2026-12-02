#!/bin/sh
apk del device-xiaomi-haydn-systemd 2>&1 | head -8
echo "== world tail"; tail -5 /etc/apk/world; wc -l /etc/apk/world
echo "== which pkg errored"
apk -v info 2>/dev/null | wc -l
python3 - <<'PY'
import re
cur={}
bad=[]
for line in open('/lib/apk/db/installed'):
    line=line.rstrip('\n')
    if not line:
        if cur.get('f'): bad.append(cur)
        cur={}
        continue
    k,v=line[0],line[2:]
    if k=='P': cur['P']=v
    if k=='V': cur['V']=v
    if k=='f': cur['f']=v
for b in bad: print('flags', b)
PY
