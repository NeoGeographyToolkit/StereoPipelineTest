#!/bin/bash
source ../bin/setup_env.sh

for i in 1 2 3; do
  for file in run/run$i/*.tsai run/run$i/num_points.txt; do
    gold=gold/run$i/$(basename $file)

    if [ ! -e "$file" ]; then
        echo "ERROR: File $file does not exist."
        exit 1;
    fi

    if [ ! -e "$gold" ]; then
        echo "ERROR: File $gold does not exist."
        exit 1;
    fi

    echo diff $file $gold
    diff=$(diff $file $gold | head -n 50)

    echo diff is $diff
    if [ "$diff" != "" ]; then
        echo Validation failed
        exit 1
    fi
  done
done

# The three projection forms must agree
for i in 2 3; do
  for file in run/run1/*.tsai; do
    if ! cmp -s $file run/run$i/$(basename $file); then
      echo "Validation failed: $file differs from run$i"
      exit 1
    fi
  done
done

echo Validation succeeded
exit 0
