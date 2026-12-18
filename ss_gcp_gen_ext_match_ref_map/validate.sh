#!/bin/bash
source ../bin/setup_env.sh

for file in run/map.tif run/run.gcp; do

  gold=gold/$(basename $file)

  if [ ! -e "$file" ]; then
      echo "ERROR: File $file does not exist."
      exit 1;
  fi

  if [ ! -e "$gold" ]; then
      echo "ERROR: File $gold does not exist."
      exit 1;
  fi

  if [ "$file" = "run/map.tif" ]; then
    rm -fv "$file.aux.xml"
    rm -fv "$gold.aux.xml"
    gdalinfo -stats $file | grep -v Files | grep -v -i tif > run/run.txt
    gdalinfo -stats $gold | grep -v Files | grep -v -i tif > gold/run.txt
    ans=$(diff run/run.txt gold/run.txt)
    rm -f run/run.txt gold/run.txt "$file.aux.xml" "$gold.aux.xml"
    echo Diff is $ans
    if [ -n "$ans" ]; then
      echo Validation failed
      exit 1
    fi
  else
    ans=$(diff $file $gold)
    echo Diff is $ans
    if [ -n "$ans" ]; then
      echo Validation failed
      exit 1
    fi
  fi
done

# With the true camera, the GCP must reproject to where the matches put them
report=run/ba/run-gcp-report.csv
if [ ! -e "$report" ]; then
  echo "ERROR: File $report does not exist."
  exit 1
fi
max_err=$(grep -v '^#' $report | awk -F, 'BEGIN {m = 0} {if ($7 > m) m = $7} END {print m}')
echo Max GCP reprojection error is $max_err pixels
if awk -v m="$max_err" 'BEGIN {exit !(m > 0.001)}'; then
  echo Validation failed
  exit 1
fi

echo Validation succeeded
exit 0
