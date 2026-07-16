#!/bin/bash

set -e

if [ "$#" -ne 2 ]; then
    echo "Usage: ./download.sh YEAR MONTH"
    echo "Example: ./download.sh 2015 1"
    exit 1
fi

YEAR="$1"
MONTH="$2"
MONTH_PADDED=$(printf "%02d" "$MONTH")

BASE_URL="https://transtats.bts.gov/PREZIP"
FILENAME="On_Time_Reporting_Carrier_On_Time_Performance_1987_present_${YEAR}_${MONTH}.zip"

TMPDIR=$(mktemp -d)
ZIPFILE="${TMPDIR}/${FILENAME}"

echo "Downloading YEAR=${YEAR} MONTH=${MONTH}"
echo "${BASE_URL}/${FILENAME}"

curl --fail --location --retry 3 \
    --output "$ZIPFILE" \
    "${BASE_URL}/${FILENAME}"

echo "Downloaded:"
ls -lh "$ZIPFILE"

# Confirm that the downloaded file really is a ZIP file.
if ! unzip -t "$ZIPFILE" >/dev/null 2>&1; then
    echo "ERROR: Downloaded file is not a valid ZIP archive."
    echo "File information:"
    file "$ZIPFILE"
    head -c 500 "$ZIPFILE"
    echo
    rm -rf "$TMPDIR"
    exit 1
fi

unzip -q "$ZIPFILE" -d "$TMPDIR"

CSVFILE=$(find "$TMPDIR" -maxdepth 1 -type f -iname "*.csv" | head -n 1)

if [ -z "$CSVFILE" ]; then
    echo "ERROR: No CSV file was found in the ZIP archive."
    rm -rf "$TMPDIR"
    exit 1
fi

OUTPUT="${YEAR}${MONTH_PADDED}.csv"

mv "$CSVFILE" "$OUTPUT"
rm -rf "$TMPDIR"

echo "Created:"
ls -lh "$OUTPUT"
