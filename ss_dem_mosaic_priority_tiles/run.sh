#!/bin/bash

set -x verbose
rm -rfv run

# Priority blending of DEMs that do not cover the whole mosaic. Areas covered
# by no DEM must stay no-data. A tile made alone must agree with the same tile
# made with the others, though the last DEM is only in the tile margin.

mkdir -p run
echo ../data/dem_mosaic_sanluis_ned_36m.tif           > run/dems.txt
echo ../data/dem_mosaic_sanluis_srtm_36m.tif          >> run/dems.txt
echo ../data/dem_mosaic_sanluis_srtm_72m_plus10m.tif  >> run/dems.txt

dem_mosaic -l run/dems.txt --priority-blending-length 70 -o run/full.tif

dem_mosaic -l run/dems.txt --priority-blending-length 70 \
  --tile-size 64 --tile-index 62 -o run/tile

dem_mosaic -l run/dems.txt --priority-blending-length 70 \
  --save-dem-weight 1 -o run/weight1.tif
