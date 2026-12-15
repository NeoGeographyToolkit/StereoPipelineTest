#!/bin/bash

# Ignore the matches in the input nvm and build the tracks from scratch
# from new pairwise matches.

set -x verbose
rm -rfv run

dataDir=../data/rig_calibrator_example_3_cameras
cams="nav_cam sci_cam haz_cam"

rig_calibrator                                       \
    --rig-config ${dataDir}/rig_input/rig_config.txt \
    --nvm ${dataDir}/rig_theia/cameras.nvm           \
    --no-nvm-matches                                 \
    --camera-poses-to-float "$cams"                  \
    --intrinsics-to-float ""                         \
    --depth-to-image-transforms-to-float "$cams"     \
    --affine-depth-to-image                          \
    --bracket-len 2.0                                \
    --depth-tri-weight 1000                          \
    --tri-weight 10                                  \
    --tri-robust-threshold 0.1                       \
    --num-iterations 5                               \
    --num-passes 1                                   \
    --num-overlaps 4                                 \
    --num-match-threads 8                            \
    --num-threads 1                                  \
    --out-dir run
