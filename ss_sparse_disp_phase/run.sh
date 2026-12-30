#!/bin/bash

# Standalone sparse_disp runs with the phase correlation sub-pixel modes, 23 (the
# subspace method of Hoge) and 24 (the upsampled DFT method of Guizar-Sicairos et
# al.), on the cross-modal desert pair of airborne lidar intensity versus NAIP. The
# mode 23 run also exercises --median-test. The three text match files are the
# products that are validated.

set -x verbose
rm -rfv run

for mode in 23 24; do
  sparse_disp \
    ../data/AZ_desert_lidar.tif \
    ../data/AZ_desert_naip.tif \
    run/m${mode} \
    --coarse 30 --fine 30 \
    --xsearch 80 --ysearch 80 \
    --subpixel-mode ${mode} \
    --save-match-file \
    --matches-as-txt \
    --nodata-value 0 \
    --processes 4
done

sparse_disp \
  ../data/AZ_desert_lidar.tif \
  ../data/AZ_desert_naip.tif \
  run/m23_median_test \
  --coarse 30 --fine 30 \
  --xsearch 80 --ysearch 80 \
  --subpixel-mode 23 \
  --median-test 2 \
  --save-match-file \
  --matches-as-txt \
  --nodata-value 0 \
  --processes 4
