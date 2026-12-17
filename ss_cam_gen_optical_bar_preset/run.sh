#!/bin/bash
set -x verbose
rm -rfv run
mkdir -p run

# cam_gen for an optical bar camera with the design motion from a preset. The
# sample file needs a velocity line, so add one to the existing sample. This is a
# KH-4B frame. Make it with the KH-4B preset as the aft camera (velocity, no motion
# compensation), and the KH-4A preset as the forward camera (motion compensation
# with a negative sign, no velocity). The KH-9 preset must be refused, as its focal
# length is not that of the sample.
# Velocity-model template, as in the KH-9 doc: no speed, tilt, or motion
# compensation from the older model.
sed -e 's/^speed = .*/speed = 0/'                                           \
    -e 's/^forward_tilt = .*/forward_tilt = 0/'                             \
    -e 's/^motion_compensation_factor = .*/motion_compensation_factor = 0/' \
    -e 's/^scan_dir = left$/scan_dir = left\nvelocity = 0 0 0/'             \
  ../data/DS1105-2248DA079_optical_bar.tsai > run/sample.tsai

ll_vals='99.55 31.266 101.866 31.55 101.916 31.416 99.55 31.133'
for v in kh4b,aft kh4a,forward kh9,forward; do
  p=${v%,*}
  c=${v#*,}
  cam_gen                                       \
    --camera-type opticalbar                    \
    --lon-lat-values "$ll_vals"                 \
    --sample-file run/sample.tsai               \
    ../data/DS1105-2248DA079.tif                \
    --reference-dem ../data/optical_bar_dem.tif \
    --refine-camera                             \
    --optical-bar-preset $p                     \
    --optical-bar-camera $c                     \
    -o run/run-$p-$c.tsai
  echo $? > run/status-$p-$c.txt
done
