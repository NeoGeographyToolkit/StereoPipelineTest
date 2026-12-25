#!/bin/bash
source ../bin/setup_env.sh

for dir in kml_out kml_u8; do

  # The same tile tree as the gold. A GDAL .aux.xml stats cache is not part of it.
  run_files=$(cd run/$dir 2>/dev/null && find . -type f ! -name '*.aux.xml' | sort)
  gold_files=$(cd gold/$dir 2>/dev/null && find . -type f ! -name '*.aux.xml' | sort)
  if [ "$run_files" == "" ] || [ "$run_files" != "$gold_files" ]; then
    echo "Validation failed: the files in run/$dir and gold/$dir differ"
    exit 1
  fi

  # The kml files must agree exactly, and the tiles must have the same stats
  for file in $run_files; do
    run_file=run/$dir/$file
    gold_file=gold/$dir/$file
    if [[ $file == *.kml ]]; then
      diff=$(diff $run_file $gold_file)
    else
      diff=$(diff <(gdalinfo -stats $run_file | grep STATISTICS_) \
                  <(gdalinfo -stats $gold_file | grep STATISTICS_))
    fi
    echo "diff $run_file $gold_file: $diff"
    if [ "$diff" != "" ]; then
      echo "Validation failed"
      exit 1
    fi
  done

  # The top tile must not be black
  max=$(gdalinfo -stats run/$dir/$dir.png | grep STATISTICS_MAXIMUM | head -n 1 | \
    cut -d= -f2)
  echo "Max of band 1 of the top tile in $dir: $max"
  if [ "$(echo "$max < 50" | bc)" == "1" ]; then
    echo "Validation failed: the top tile in $dir is nearly black"
    exit 1
  fi
done

echo Validation succeeded
exit 0
