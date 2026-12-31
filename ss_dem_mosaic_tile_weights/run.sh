#!/bin/bash

set -x verbose
rm -rfv run

# Make one tile with external weights and the index map. The first DEM does
# not reach this tile, so it is not loaded, and each loaded DEM must still use
# its own weight and index in the input list.

mkdir -p run
echo ../data/dem_mosaic_sanluis_ned_36m.tif           > run/dems.txt
echo ../data/dem_mosaic_sanluis_srtm_36m.tif          >> run/dems.txt
echo ../data/dem_mosaic_sanluis_srtm_72m_plus10m.tif  >> run/dems.txt

# Weights 1, 3, 1 on the DEM footprints
image_calc -c "var_0*0+1" --output-nodata-value -32768 -d float32 \
  ../data/dem_mosaic_sanluis_ned_36m.tif -o run/w0.tif
image_calc -c "var_0*0+3" --output-nodata-value -32768 -d float32 \
  ../data/dem_mosaic_sanluis_srtm_36m.tif -o run/w1.tif
image_calc -c "var_0*0+1" --output-nodata-value -32768 -d float32 \
  ../data/dem_mosaic_sanluis_srtm_72m_plus10m.tif -o run/w2.tif
ls run/w0.tif run/w1.tif run/w2.tif > run/weights.txt

# The whole mosaic, then one tile, with weights
dem_mosaic -l run/dems.txt --weight-list run/weights.txt -o run/full.tif
dem_mosaic -l run/dems.txt --weight-list run/weights.txt          \
  --tile-size 64 --tile-index 63 -o run/tile

# The same tile, with the index map
dem_mosaic -l run/dems.txt --first --save-index-map               \
  --tile-size 64 --tile-index 63 -o run/tile
