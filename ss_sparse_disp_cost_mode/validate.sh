#!/bin/bash
source ../bin/setup_env.sh

# The products are two plain-text match files (x1 y1 unc1 x2 y2 unc2), one per
# cost mode. This test runs on Linux (lunokhod1) only, where the run and the
# gold are produced on the same platform, so an exact comparison is used.

status=0
for mode in hopc ncc; do
  file=$(ls run/${mode}-*.txt 2>/dev/null)
  gold=$(ls gold/${mode}-*.txt 2>/dev/null)

  if [ ! -e "$file" ]; then
    echo "ERROR: no match file produced by sparse_disp for cost mode ${mode}."
    status=1
    continue
  fi

  if [ ! -e "$gold" ]; then
    echo "ERROR: gold match file does not exist for cost mode ${mode}."
    status=1
    continue
  fi

  echo "Comparing $file and $gold"
  if cmp -s "$file" "$gold"; then
    echo "  cost mode ${mode}: match"
  else
    echo "  cost mode ${mode}: MISMATCH"
    status=1
  fi
done

if [ "$status" -eq 0 ]; then
  echo Validation succeeded
  exit 0
fi

echo Validation failed
exit 1
