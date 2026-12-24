#!/bin/bash

# Standalone sparse_disp runs with the HOPC and NCC cost functions on a
# cross-modal pair from the same USGS 3DEP lidar survey over Las Vegas, at 3 m
# per pixel: the lidar intensity image versus the hillshade of the lidar DSM. The
# hillshade crop is offset by (-3, 2) pixels. HOPC recovers this shift for most
# matches, while NCC is biased by about 1.2 pixels per axis. The cost mode is
# given by name for HOPC and by number for NCC, to exercise both forms. The two
# text match files are the products that are validated.

set -x verbose
rm -rfv run

sparse_disp \
  ../data/LasVegas_lidar_intensity_crop.tif \
  ../data/LasVegas_lidar_dsm_hillshade_crop.tif \
  run/hopc \
  --cost-mode hopc \
  --template 100 \
  --xsearch 140 --ysearch 140 \
  --coarse 50 --fine 50 \
  --subpixel-mode 20 \
  --save-match-file \
  --matches-as-txt \
  --processes 4

sparse_disp \
  ../data/LasVegas_lidar_intensity_crop.tif \
  ../data/LasVegas_lidar_dsm_hillshade_crop.tif \
  run/ncc \
  --cost-mode 2 \
  --template 100 \
  --xsearch 140 --ysearch 140 \
  --coarse 50 --fine 50 \
  --subpixel-mode 20 \
  --save-match-file \
  --matches-as-txt \
  --processes 4
