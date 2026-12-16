#!/bin/bash
source ../bin/setup_env.sh

# Check the preset values (focal length, motion compensation factor and its sign,
# velocity, no speed), compare with the gold to a tolerance, and check that the
# KH-9 preset was refused for this KH-4B sample.

check() {
  # file, focal length, motion compensation factor, 1 if a velocity is expected
  awk -v f=$2 -v m=$3 -v hv=$4 '
    function abs(x) { return x < 0 ? -x : x }
    /^f = /     { ff = $3 }
    /^speed = / { sp = $3 }
    /^motion_compensation_factor = / { mc = $3 }
    /^velocity = / { vel = sqrt($3 * $3 + $4 * $4 + $5 * $5) }
    END {
      bad = (abs(ff - f) > 1e-6 || abs(mc - m) > 1e-6 || sp != 0)
      if (hv == 1 && vel < 100) bad = 1
      if (hv == 0 && vel != 0) bad = 1
      printf "f %s mcf %s speed %s |v| %s\n", ff, mc, sp, vel
      exit bad
    }' $1
}

for v in "kh4b-aft 0.6096 0 1" "kh4a-forward 0.6096 -0.014 0"; do
  set -- $v
  file=run/run-$1.tsai
  gold=gold/run-$1.tsai
  if [ ! -e "$file" ] || [ ! -e "$gold" ]; then
    echo "ERROR: $file or $gold does not exist."
    echo Validation failed
    exit 1
  fi
  echo Checking $file
  if ! check $file $2 $3 $4; then
    echo "ERROR: $file does not have the preset values."
    echo Validation failed
    exit 1
  fi
  ans=$(../bin/max_err.pl $file $gold 1e-6)
  if [ "$ans" != "1" ]; then
    ../bin/max_err.pl $file $gold
    echo Validation failed
    exit 1
  fi
done

if [ "$(cat run/status-kh9-forward.txt 2>/dev/null)" = "0" ] ||
   [ -e run/run-kh9-forward.tsai ]; then
  echo "ERROR: The KH-9 preset should be refused for this sample."
  echo Validation failed
  exit 1
fi

echo Validation succeeded
exit 0
