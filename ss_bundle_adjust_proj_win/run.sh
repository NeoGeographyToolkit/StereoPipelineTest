#!/bin/bash

set -x verbose
rm -rfv run

# Test --proj-win with --proj-str in three forms that name the same projection:
# an EPSG code, a PROJ string with no ellipsoid (taken from --datum), and a PROJ
# string with the datum. All must keep the same points and give the same
# cameras. The window keeps about half the points.
win="380000 7570000 447690 7710000"
i=0
for proj in "EPSG:32606" "+proj=utm +zone=6 +units=m" \
  "+proj=utm +zone=6 +datum=WGS84 +units=m"; do
  i=$((i+1))
  bundle_adjust ../data/left_sub16.tif ../data/right_sub16.tif \
    ../data/left_sub16.photometrix.tsai                        \
    ../data/right_sub16.photometrix.tsai                       \
    --inline-adjustments -t pinhole --datum WGS84              \
    --ip-per-tile 1000 --threads 1                             \
    --proj-win $win --proj-str "$proj"                         \
    -o run/run$i/run
  grep -v "^#" run/run$i/run-final_residuals_pointmap.csv | wc -l | \
    tr -d ' ' > run/run$i/num_points.txt
done
