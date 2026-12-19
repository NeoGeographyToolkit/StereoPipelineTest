#!/bin/bash
source ../bin/setup_env.sh

file=run/M120168714LE.lronaccal.lronacecho.cropped.noproj.mosaic.norm.cub
gold=gold/$(basename $file)

if [ ! -e "$file" ]; then
    echo "ERROR: File $file does not exist."
    exit 1;
fi

if [ ! -e "$gold" ]; then
    echo "ERROR: File $gold does not exist."
    exit 1;
fi

# Remove cached xmls
rm -fv "$file.aux.xml"
rm -fv "$gold.aux.xml"

cmp_stats.sh $file $gold
gdalinfo -stats $file | grep -v Files | grep -v -i $file > run/run.txt
gdalinfo -stats $gold | grep -v Files | grep -v -i $gold > gold/run.txt

# The statistics differ in the last digits across builds, so compare the
# numbers with a tolerance.
max_err.pl run/run.txt gold/run.txt # print the error
ans=$(max_err.pl run/run.txt gold/run.txt 1e-9) # 1 if the error is below tol
cat run/run.txt

rm -f run/run.txt gold/run.txt

if [ "$ans" != "1" ]; then
    echo Validation failed
    exit 1
fi

echo Validation succeeded
exit 0
