#!/bin/bash
source ../bin/setup_env.sh

# The result must equal the first band. Compare to that, not to a gold.
file=run/first_band.tif
ref=run/band1.tif
for f in $file $ref; do
  if [ ! -e "$f" ]; then
    echo "ERROR: File $f does not exist."
    exit 1
  fi
done

stats() {
  gdalinfo -stats $1 | grep -E "Size is|STATISTICS_"
}
diff=$(diff <(stats $file) <(stats $ref))
stats $file
echo diff is $diff
if [ "$diff" != "" ]; then
  echo Validation failed
  exit 1
fi

echo Validation succeeded
exit 0
