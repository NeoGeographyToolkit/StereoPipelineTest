#!/bin/bash

set -x verbose
rm -rfv run

pc_align ../data/rock_dem_50pct.tif ../data/lat_lon_z.csv --csv-format "1:lat 2:lon 3:height_above_datum" --save-transformed-source-points --save-inv-transformed-reference-points --output-prefix run/run --max-num-reference-points 50000 --max-num-source-points 3000  --max-displacement 50 --alignment-method fgr

