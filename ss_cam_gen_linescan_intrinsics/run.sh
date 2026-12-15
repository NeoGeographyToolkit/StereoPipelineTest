#!/bin/bash

# Give an ASTER nadir linescan camera the intrinsics of another nadir camera of the
# same pass, with the orientations rotated so each pixel sees the same ground. The
# image is blank, as only its size is used.

set -x verbose
rm -rfv run

cam_gen --camera-type linescan                               \
  ../data/aster_blank_4100x4200.tif                          \
  --input-camera ../data/aster_185211_3N_ba.json             \
  --linescan-intrinsics-from ../data/aster_185304_3N_ba.json \
  -o run/run.json
