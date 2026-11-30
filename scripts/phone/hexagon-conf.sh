#!/bin/sh
echo '=== conf'
cat /usr/share/hexagonrpcd/hexagonrpcd-sdsp.conf 2>&1
ls -la /usr/share/hexagonrpcd/ 2>&1
echo '=== strings config'
strings /usr/bin/hexagonrpcd | grep -iE 'fw_dir|\.conf|hexagonfs|sns_reg' | head -20
echo '=== help'
hexagonrpcd -h 2>&1 | head -20
