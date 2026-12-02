#!/bin/sh
for i in 1 2 3 4 5 6; do
	r=$(sh /tmp/pp.sh | grep -cE "Error opening")
	s=$(grep -c "supported\.$" /tmp/pa-probe/log)
	f=$(grep -c "working profile" /tmp/pa-probe/log)
	echo "run $i: open_errors=$r supported_profiles=$s failed_card=$f"
done
