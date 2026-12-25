#!/bin/bash

set -x verbose
rm -rfv run
mkdir run

# A 3-band image whose first band differs from the other two. image_calc must
# read only the first band of a multi-band image.
image_calc -c "var_0 + 1000" ../data/dem1_10pct.tif -o run/band1.tif
gdalbuildvrt -q -separate run/three_bands.vrt run/band1.tif \
  ../data/dem1_10pct.tif ../data/dem1_10pct.tif
image_calc -c "var_0" run/three_bands.vrt -o run/first_band.tif
