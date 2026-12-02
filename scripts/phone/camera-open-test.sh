#!/bin/sh
echo "step1" > /home/user/cam-status
v4l2-ctl -d /dev/video0 --get-fmt-video >> /home/user/cam-status 2>&1
echo "step2 open ok" >> /home/user/cam-status
cat /home/user/cam-status
