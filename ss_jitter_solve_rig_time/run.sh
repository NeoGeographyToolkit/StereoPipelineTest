#!/bin/bash

set -x verbose
rm -rfv run
mkdir -p run/in

# jitter_solve with a fwd/aft linescan rig whose sensors see the same ground at
# different times, as for ASTER. Each strip is cut into scenes. Aft scene k sees
# the ground of fwd scene k later in time, so it straddles two fwd cameras. Fwd
# scene 0 has no aft image at its times, and aft scene 2 ends after the last fwd
# scene, so it is solved without the rig. Fwd scene 3 has no matches and is held
# only by the rig. One orbital group, with orbit continuity. The cameras start
# with jitter, and are compared with the true ones in validate.sh.

dem=../data/sat_sim_DEM.tif
ortho=../data/sat_sim_ortho.tif

cat > run/rig.txt <<'EOF'
ref_sensor_name: fwd

sensor_name: fwd
focal_length: 2000
optical_center: 150 1300
distortion_coeffs:
distortion_type: no_distortion
image_size: 300 2600
distorted_crop_size: 300 2600
undistorted_image_size: 300 2600
ref_to_sensor_transform: 1 0 0 0 1 0 0 0 1 0 0 0
depth_to_image_transform: 1 0 0 0 1 0 0 0 1 0 0 0
ref_to_sensor_timestamp_offset: 0

sensor_name: aft
focal_length: 2000
optical_center: 150 1300
distortion_coeffs:
distortion_type: no_distortion
image_size: 300 2600
distorted_crop_size: 300 2600
undistorted_image_size: 300 2600
ref_to_sensor_transform: 1 0 0 0 1 0 0 0 1 0 0 0
depth_to_image_transform: 1 0 0 0 1 0 0 0 1 0 0 0
ref_to_sensor_timestamp_offset: 0
EOF

# The true strips, with images, and the same orbit with jitter, cameras only. The
# ground offsets make the fwd sensor look 2 km ahead and the aft one 2 km behind.
for v in true jitter; do
  if [ $v = true ]; then opt="--horizontal-uncertainty 0,0,0"; fi
  if [ $v = jitter ]; then
    opt="--jitter-frequency 4.5 --horizontal-uncertainty 20,20,0 --no-images"
  fi
  sat_sim --dem $dem --ortho $ortho -o run/$v --rig-config run/rig.txt \
    --rig-sensor-ground-offsets 0,0,0,2000,0,0,0,-2000                \
    --sensor-type linescan --save-as-csm --model-time                 \
    --first 480 500 20000 --last 480 2250 20000 --num 100             \
    --first-ground-pos 480 500 --last-ground-pos 480 2250             \
    --velocity 7000 --roll 0 --pitch 0 --yaw 0 $opt --threads 4
done

# Scenes of 150 lines: fwd k starts at line 130 k, aft k at line 260 + 130 k
: > run/images.txt
: > run/cameras.txt
for s in fwd aft; do
  if [ $s = fwd ]; then ks="0 1 2 3"; off=0; else ks="0 1 2"; off=260; fi
  for k in $ks; do
    b=$((off + 130 * k))
    n=run/in/strip-$s-$k
    gdal_translate -q -srcwin 0 $b 300 150 run/true-$s.tif $n.tif
    cam_gen --camera-type linescan run/true-$s.tif                \
      --input-camera run/true-$s.json --linescan-crop $b 150      \
      -o $n.true.json
    cam_gen --camera-type linescan run/true-$s.tif                \
      --input-camera run/jitter-$s.json --linescan-crop $b 150    \
      -o $n.json
    echo $n.tif >> run/images.txt
    echo $n.json >> run/cameras.txt
  done
done
cp run/images.txt run/group.txt

# Matches only
bundle_adjust --image-list run/images.txt --camera-list run/cameras.txt \
  --num-iterations 0 --ip-per-image 10000 --threads 1 -o run/ba/run

# Solve with and without the rig
for v in rig norig; do
  if [ $v = rig ]; then
    rig="--rig-config run/true-rig_config.txt --fix-rig-translations"
    rig="$rig --bracket-len 0.1"
  else
    rig=""
  fi
  jitter_solve --image-list run/images.txt --camera-list run/cameras.txt \
    --match-files-prefix run/ba/run --num-iterations 20 --num-passes 1  \
    --heights-from-dem $dem --heights-from-dem-uncertainty 10           \
    --camera-position-uncertainty 10,10                                  \
    --orbital-group-list run/group.txt --orbit-uncertainty 10,10         \
    --orbit-continuity-uncertainty 1                                     \
    $rig --threads 1 -o run/$v/run > run/$v.log 2>&1
done

# Median pixel difference of each camera from the true one, before and after
med() {
  cam_test --image $1 --cam1 $2 --cam2 $3 --sample-rate 5 2>&1 |
    grep -A3 "cam1 to cam2 pixel diff" | grep Median | awk '{print $2}'
}
echo "# image before rig norig" > run/medians.txt
for n in $(cat run/images.txt); do
  b=${n%.tif}
  s=$(basename $b)
  echo $s $(med $n $b.true.json $b.json)                           \
    $(med $n $b.true.json run/rig/run-$s.adjusted_state.json)      \
    $(med $n $b.true.json run/norig/run-$s.adjusted_state.json) >> run/medians.txt
done
grep "without the rig" run/rig.log > run/offrig.txt
cat run/medians.txt run/offrig.txt
