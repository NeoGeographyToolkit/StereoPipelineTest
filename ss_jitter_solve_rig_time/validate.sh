#!/bin/bash
source ../bin/setup_env.sh

# Check against the true cameras, not a gold copy: each solved camera must be
# within 1.2 pixels (median) of the true one (the jitter starts at about 1.8), the
# fwd scene with no matches must do better with the rig than without, and only aft
# scene 2 must be solved without the rig.

if [ ! -s run/medians.txt ] || [ ! -e run/offrig.txt ]; then
  echo "ERROR: run/medians.txt or run/offrig.txt is missing."
  echo Validation failed
  exit 1
fi
cat run/medians.txt run/offrig.txt

if [ "$(grep -vc '^#' run/medians.txt)" != "7" ]; then
  echo "ERROR: Expecting 7 images in run/medians.txt."
  echo Validation failed
  exit 1
fi

ans=$(awk '!/^#/ {
  if (NF != 4 || $3 > 1.2 || $4 > 3.0) bad = 1
  if ($1 == "strip-fwd-3" && $3 >= $4) bad = 1
} END { print bad + 0 }' run/medians.txt)
if [ "$ans" != "0" ]; then
  echo "ERROR: A solved camera is too far from the true one."
  echo Validation failed
  exit 1
fi

if [ "$(grep -c . run/offrig.txt)" != "1" ] ||
   ! grep -q "strip-aft-2.tif without the rig" run/offrig.txt; then
  echo "ERROR: Expecting only strip-aft-2 to be solved without the rig."
  echo Validation failed
  exit 1
fi

echo Validation succeeded
exit 0
