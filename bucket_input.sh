#!/bin/bash

SRC_REMOTE="r1"
DST_REMOTE="r2"
LOG_DIR="/var/log/rclone_jobs"
mkdir -p "$LOG_DIR"

# Get bucket list
echo "Fetching bucket list..."
mapfile -t BUCKETS < <(rclone lsd ${SRC_REMOTE}: --fast-list | awk '{print $5}')

echo "Buckets found:"
i=1
for b in "${BUCKETS[@]}"; do
    echo "[$i] $b"
    ((i++))
done
echo "[0] All buckets"

read -p "Select bucket (enter number, separated by comma): " choice

run_rclone() {
    local bucket=$1
    local logfile="$LOG_DIR/transfer_${bucket}_$(date +%Y%m%d_%H%M%S).log"
    
    echo -e "===> \033[0;34mProcessing bucket: $bucket\033[0m"
    echo "Log file: $logfile"

    rclone copy "${SRC_REMOTE}:$bucket" "${DST_REMOTE}:$bucket" \
        --progress \
        --transfers 32 \
        --checkers 64 \
        --fast-list \
        --s3-chunk-size 64M \
        --buffer-size 32M \
        --create-empty-src-dirs \
        --retries 3 \
        --low-level-retries 10 \
        --log-file="$logfile" \
        --log-level=ERROR

    if [ $? -ne 0 ]; then
        echo -e "\033[0;31mWarning: Errors detected in bucket $bucket. Running explicit retry pass...\033[0m"
        rclone copy "${SRC_REMOTE}:$bucket" "${DST_REMOTE}:$bucket" \
            --progress \
            --transfers 16 \
            --checkers 32 \
            --fast-list \
            --buffer-size 16M \
            --log-file="$logfile" \
            --log-level=ERROR
    else
        echo -e "\033[0;32mTransfer bucket $bucket completed successfully.\033[0m"
    fi

    # Check size
    echo "--- Size Verification ---"
    echo "Source:"
    rclone size "${SRC_REMOTE}:$bucket"
    echo "Destination:"
    rclone size "${DST_REMOTE}:$bucket"
    echo "--------------------------------------"
}

if [[ "$choice" -eq 0 ]]; then
    echo "Copying all buckets"
    for b in "${BUCKETS[@]}"; do
        run_rclone "$b"
    done
else
    IFS="," read -ra indices <<<"$choice"
    for idx in "${indices[@]}"; do
        if ((idx >= 1 && idx <= ${#BUCKETS[@]})); then
            bucket="${BUCKETS[$((idx - 1))]}"
            echo "You chose bucket: $bucket"
            run_rclone "$bucket"
        else
            echo "Invalid index: $idx"
        fi
    done
fi
