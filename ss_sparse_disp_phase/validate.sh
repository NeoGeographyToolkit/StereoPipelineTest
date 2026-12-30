#!/bin/bash
source ../bin/setup_env.sh

# The products are three plain-text match files (x1 y1 unc1 x2 y2 unc2), one per
# run. This test runs on Linux (lunokhod1) only, where the run and the gold are
# produced on the same platform, so an exact comparison is used.

status=0
for name in m23 m24 m23_median_test; do
  file=$(ls run/${name}-*.txt 2>/dev/null)
  gold=$(ls gold/${name}-*.txt 2>/dev/null)

  if [ ! -e "$file" ]; then
    echo "ERROR: no match file produced by sparse_disp for run ${name}."
    status=1
    continue
  fi

  if [ ! -e "$gold" ]; then
    echo "ERROR: gold match file does not exist for run ${name}."
    status=1
    continue
  fi

  echo "Comparing $file and $gold"
  if cmp -s "$file" "$gold"; then
    echo "  run ${name}: match"
  else
    echo "  run ${name}: MISMATCH"
    status=1
  fi
done

if [ "$status" -eq 0 ]; then
  echo Validation succeeded
  exit 0
fi

echo Validation failed
exit 1
