function get_elapsed_time() {
    local start_datetime="$1"
    local end_datetime="$2"

    local start_time=$(date -d "$start_datetime" +%s)
    local end_time=$(date -d "$end_datetime" +%s)
    local elapsed_seconds=$((end_time - start_time))

    local hours=$((elapsed_seconds / 3600))
    local minutes=$(( (elapsed_seconds % 3600) / 60 ))
    local seconds=$((elapsed_seconds % 60))

    printf "%02d:%02d:%02d\n" $hours $minutes $seconds
}
