#!/bin/bash

# Get the directory of the current script
SCRIPT_DIR=$(dirname "$0")

# Check if a FASTQ file is provided
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <fastq_file>"
    exit 1
fi

FASTQ_FILE=$1

# Check if the provided file exists
if [ ! -f "$FASTQ_FILE" ]; then
    echo "Error: File '$FASTQ_FILE' not found!"
    exit 1
fi

echo "Processing FASTQ file: $FASTQ_FILE"

# Count number of reads in FASTQ file
## Count the number of lines in the FASTQ file
LINE_COUNT=$(wc -l < "$FASTQ_FILE")
## Calculate the number of reads (4 lines per read)
READ_COUNT=$((LINE_COUNT / 4))

echo "Number of reads in $FASTQ_FILE: $READ_COUNT"

# Pull out the 2 lines of sequence from FASTQ file & trim newline
SEQUENCE=$(awk 'NR==2 || NR==6' $FASTQ_FILE | tr -d '\n')

# Count number of characters in sequence
TOTAL_BASE_COUNT="${#SEQUENCE}"
echo "Total number of bases in $FASTQ_FILE: $TOTAL_BASE_COUNT"

# Use regular expression to pull out all the Gs & Cs
ONLY_GC="${SEQUENCE//[^G^C]/}"
# Count every G and C
GC_COUNT="${#ONLY_GC}"
echo "Total number of Gs and Cs in $FASTQ_FILE: $GC_COUNT"

# Alternate way to count total occurances of Gs & Cs
# -o for only match string
# wc -l for count whole characters in the line
GC_COUNT2=$(grep -o '[^G^C]' <<< "$SEQUENCE" | wc -l)

# Calculate GC percentage to 2 decimal places
GC_PERCENT=$(awk "BEGIN {printf \"%.2f\", $GC_COUNT / $TOTAL_BASE_COUNT * 100}")
echo "Percentage of Gs and Cs in $FASTQ_FILE: $GC_PERCENT%"