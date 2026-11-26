#!/bin/bash

ml purge
ml unuse /srv/software/modulefiles:/srv/software/easybuild/h100/modules/all:/srv/software/easybuild/a100/modules/all
ml unuse /opt/ohpc/pub/modulefiles

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CSV_FILE="$SCRIPT_DIR/software_installed.csv"

MAX_SOFTWARE=10
count=0

# Initialize CSV file
printf 'Software,Installed Versions\n' > "$CSV_FILE"

# Retrieve available modules
MODULES=$(module -t avail 2>&1)

# Extract unique software names
echo "$MODULES" |
    awk -F'/' 'NF >= 2 && $1 !~ /[[:space:]:]/ && $1 != "" {print $1}' |
    sort -u |
    while read -r SOFTWARE; do

        # Retrieve all installed versions of the software
        VERSIONS=$(echo "$MODULES" |
            awk -F'/' -v sw="$SOFTWARE" '$1 == sw {print $2}' |
            sort -u |
            paste -sd ',' -)

        # Append software and versions to the CSV
        printf '%s,"%s"\n' "$SOFTWARE" "$VERSIONS" >> "$CSV_FILE"

        #count=$((count + 1))

        #if [[ "$count" -ge "$MAX_SOFTWARE" ]]; then
        #    break
            #fi

    done
