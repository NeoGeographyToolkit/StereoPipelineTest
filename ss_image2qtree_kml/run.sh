#!/bin/bash

set -x verbose
rm -rfv run

# A float DEM, which is auto-normalized
image2qtree ../data/basalt_dem_crop.tif -m kml -o run/kml_out

# An 8-bit copy of it, which must keep its values (no black tiles)
mkdir -p run
gdal_translate -q -ot Byte -scale 100 640 1 255 -a_nodata 0 \
  ../data/basalt_dem_crop.tif run/basalt_u8.tif
image2qtree run/basalt_u8.tif -m kml -o run/kml_u8
