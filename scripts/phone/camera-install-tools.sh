#!/bin/sh
echo '=== network'
ip -brief addr 2>&1 | head
echo '=== apk add v4l-utils'
apk add v4l-utils 2>&1 | tail -6
which media-ctl v4l2-ctl 2>&1
