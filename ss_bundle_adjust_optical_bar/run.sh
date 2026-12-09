#!/bin/bash

set -x verbose
rm -rfv run

# Bundle adjustment with optical bar cameras. This has fake images and cameras, just enough to go through the motions.
# The two images have different sizes, so each camera keeps its own optical center.
bundle_adjust ../data/DS1105-2248DA079.tif ../data/DS1105-2248DA079_crop.tif ../data/DS1105-2248DA079.tsai ../data/DS1105-2248DA079_crop.tsai -o run/run --solve-intrinsics --intrinsics-to-share 'focal_length other_intrinsics' --num-iterations 3 --num-passes 1 --inline-adjustments --max-pairwise-matches 100 --threads 1 --ip-per-image 100

