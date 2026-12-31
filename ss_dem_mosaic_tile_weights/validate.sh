#!/bin/bash
source ../bin/setup_env.sh

rm -f run/*xml gold/*xml

for f in full.tif tile-tile-063.tif tile-tile-063-first-index-map.tif; do

  file=run/$f
  gold=gold/$f

  if [ ! -e "$file" ]; then
      echo "ERROR: File $file does not exist."
      exit 1;
  fi

  if [ ! -e "$gold" ]; then
      echo "ERROR: File $gold does not exist."
      exit 1;
  fi

  cmp_stats.sh $file $gold
  gdalinfo -stats $file | grep -v Files | grep -v -i tif > run/run.txt
  gdalinfo -stats $gold | grep -v Files | grep -v -i tif > gold/run.txt

  diff=$(diff run/run.txt gold/run.txt)

  if [ "$diff" != "" ]; then
    echo Validation failed for $f
    echo diff is $diff
    exit 1
  fi
done

# The index map text file must name each DEM with its input index
diff=$(diff run/tile-index-map.txt gold/tile-index-map.txt)
if [ "$diff" != "" ]; then
  echo Validation failed for the index map text file
  echo diff is $diff
  exit 1
fi

echo Validation succeeded
exit 0
