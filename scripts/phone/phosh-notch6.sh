#!/bin/sh
echo '=== gm libs'
ls -l /usr/lib/libgmobile* /usr/lib/libgm* 2>/dev/null
echo '=== gmobile share'
find /usr/share/gmobile -maxdepth 3 2>/dev/null | head -30
echo '=== strings libgmobile for paths'
for f in /usr/lib/libgmobile*.so*; do
  echo "--- $f"
  strings "$f" | grep -iE '/usr/share|\.json|cutout|notch|device-tree|compatible' | head -25
done
echo '=== installed gmobile files'
apk info -L libgmobile 2>/dev/null | head -20
