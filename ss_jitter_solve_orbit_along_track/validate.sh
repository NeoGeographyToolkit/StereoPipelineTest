#!/bin/bash
source ../bin/setup_env.sh

# Check against the true cameras, not a gold copy: each solved camera must be
# within 1.2 pixels (median) of the true one (the jitter starts at about 1.8). The
# stats must have the along-track offset of each camera, and the stretch rate
# must be printed.

stats=run/js/run-orbit_deviation_stats.txt
if [ ! -s run/medians.txt ] || [ ! -s $stats ]; then
  echo "ERROR: run/medians.txt or $stats is missing."
  echo Validation failed
  exit 1
fi
cat run/medians.txt $stats

if [ "$(grep -vc '^#' run/medians.txt)" != "6" ]; then
  echo "ERROR: Expecting 6 images in run/medians.txt."
  echo Validation failed
  exit 1
fi

ans=$(awk '!/^#/ { if (NF != 3 || $3 > 1.2 || $3 >= $2) bad = 1 }
  END { print bad + 0 }' run/medians.txt)
if [ "$ans" != "0" ]; then
  echo "ERROR: A solved camera is too far from the true one."
  echo Validation failed
  exit 1
fi

if ! grep -q 'along_offset, final_along_dev_rms' $stats ||
   [ "$(grep -vc '^#' $stats)" != "6" ]; then
  echo "ERROR: Expecting the along-track offsets of 6 cameras in $stats."
  echo Validation failed
  exit 1
fi

if ! grep -q 'Along-track, group 0: rate .* ppm' run/js.log; then
  echo "ERROR: The along-track stretch rate is not printed in run/js.log."
  echo Validation failed
  exit 1
fi

echo Validation succeeded
exit 0
