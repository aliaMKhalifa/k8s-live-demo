#!/usr/bin/env bash
# Checks that this laptop is ready for the demo.
set -uo pipefail
fail=0
for tool in docker kind kubectl cilium hubble git curl; do
  if command -v "$tool" >/dev/null; then echo "OK       $tool"
  else echo "MISSING  $tool"; fail=1; fi
done
if docker info >/dev/null 2>&1; then
  mem=$(docker info --format '{{.MemTotal}}'); gb=$((mem / 1000000000))
  echo "OK       Docker is running with about ${gb} GB of memory"
  if [ "$gb" -lt 8 ]; then echo "WARNING  give Docker at least 8 GB (12 GB if you also run the backup cluster)"; fi
else
  echo "MISSING  Docker is not running"; fail=1
fi
if [ "$(uname -s)" = Linux ]; then
  n=$(cat /proc/sys/fs/inotify/max_user_instances)
  if [ "$n" -lt 512 ]; then
    echo "WARNING  inotify limit is low ($n). Run:"
    echo "         sudo sysctl fs.inotify.max_user_instances=512 fs.inotify.max_user_watches=524288"
  fi
fi
if [ "$fail" -eq 0 ]; then echo "All tools found."; else echo "Fix the MISSING lines first."; fi
exit "$fail"
