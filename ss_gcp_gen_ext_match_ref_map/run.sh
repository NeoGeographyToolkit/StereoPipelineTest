#!/bin/bash

set -x verbose
rm -rfv run
mkdir -p run

# Mapproject onto the grid of a longlat Mars ortho with --ref-map. Small tiles
# exercise the per-tile path, which once used the wrong projection.
mapproject --ref-map ../data/sat_sim_ortho.tif --tile-size 100              \
  --threads 1 ../data/sat_sim_DEM.tif ../data/img_pitch_minus40.tif         \
  ../data/img_pitch_minus40.tsai run/map.tif

# Stand-in for an external matcher. The mapprojected image and the ortho share
# a grid, offset by 212 columns and 395 rows. Plain text match format.
awk 'BEGIN {for (r = 20; r < 400; r += 25) for (c = 20; c < 357; c += 25) print c, r, 1, c + 212, r + 395, 1}' > run/matches.txt

# Undo the mapprojection of the matches and write the GCP
gcp_gen --camera-image ../data/img_pitch_minus40.tif                        \
  --ortho-image ../data/sat_sim_ortho.tif --dem ../data/sat_sim_DEM.tif     \
  --mapproj-image run/map.tif --match-file run/matches.txt --matches-as-txt \
  --output-prefix run/run -o run/run.gcp

# GCP reprojection errors with the true camera
bundle_adjust ../data/img_pitch_minus40.tif ../data/img_pitch_minus40.tsai  \
  run/run.gcp -o run/ba/run --num-iterations 0 -t nadirpinhole              \
  --datum D_MARS --threads 1 --fix-gcp-xyz
