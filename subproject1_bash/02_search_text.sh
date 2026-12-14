#!/bin/bash
# =============================================================
# Script 2: Searching and Text Processing (Task 4.2)
#
# Features:
# - Find files by name and extension
# - Search text using grep
# - Process text using head, tail, sort, uniq and wc
# - Search multiple files
# - Support custom search patterns
# - Save results to a report
# - Handle errors and repeated execution
# =============================================================

set -o pipefail

# ---------- Configuration ----------

SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"

WORK="$SCRIPT_DIR/sandbox/os_lab_search"
REPORT_DIR="$SCRIPT_DIR/reports"

LOG="$WORK/server.log"
REPORT="$REPORT_DIR/02_search_report.txt"

PATTERN="${1:-ERROR}"

echo "=== Script 2: Searching and Text Processing ==="
echo "Working directory: $WORK"
echo "Search pattern: $PATTERN"

# ---------- Helper Functions ----------

fail() {
    echo "[FAIL] $1" >&2
    exit 1
}

section() {
    echo
    echo "== $1 =="
}

make_dir() {
    if [ -L "$1" ]; then
        fail "Symbolic link is not allowed: $1"

    elif [ -d "$1" ]; then
        echo "[SKIP] Directory already exists: $1"

    elif mkdir -p -- "$1"; then
        echo "[OK] Directory created: $1"

    else
        fail "Could not create directory: $1"
    fi
}

check_file() {
    if [ -L "$1" ]; then
        fail "Symbolic link is not allowed: $1"

    elif [ -e "$1" ] && [ ! -f "$1" ]; then
        fail "Path is not a regular file: $1"
    fi
}

search_text() {
    local status

    grep "$@"
    status=$?

    case "$status" in
        0)
            return 0
            ;;
        1)
            echo "[INFO] No matching results"
            return 0
            ;;
        *)
            fail "Search operation failed"
            ;;
    esac
}

# ---------- Create Working Directories ----------

echo
echo "--- Create Working Directories ---"

make_dir "$SCRIPT_DIR/sandbox"
make_dir "$WORK"
make_dir "$WORK/logs"
make_dir "$WORK/data"
make_dir "$REPORT_DIR"

cd "$WORK" || fail "Could not enter working directory"

# ---------- Check File Paths ----------

for file in \
    "$LOG" \
    "$REPORT" \
    logs/old_server.log \
    logs/debug.txt \
    data/a.txt \
    data/b.txt \
    data/notes.csv
do
    check_file "$file"
done

# ---------- Create Sample Log ----------

echo
echo "--- Create Sample Log ---"

if cat > "$LOG" <<'LOGDATA'
INFO  Server started
INFO  User login: alice
WARNING Disk usage at 85%
ERROR Database connection failed
INFO  User login: bob
ERROR Database connection failed
WARNING Memory usage high
INFO  User login: alice
ERROR File not found: config.yaml
INFO  Server heartbeat
WARNING Disk usage at 85%
ERROR Database connection failed
INFO  User logout: bob
LOGDATA
then
    echo "[OK] Sample log generated"
else
    fail "Could not create sample log"
fi

# ---------- Create Additional Sample Files ----------

cp -- "$LOG" logs/old_server.log \
    || fail "Could not copy sample log"

echo "[OK] Log copied successfully"

touch -- data/a.txt data/b.txt data/notes.csv logs/debug.txt \
    || fail "Could not create sample files"

echo "[OK] Sample files are ready"

# ---------- Initialize Report ----------

{
    echo "SEARCH AND TEXT PROCESSING REPORT"
    echo "================================="
    echo "Generated on: $(date)"
    echo "Working directory: $WORK"
    echo "Search pattern: $PATTERN"
} > "$REPORT" || fail "Could not initialize report"

# ---------- Find Operations ----------

{
    section "Find all .txt files"

    find . -type f -name "*.txt" \
        || fail "Find operation failed"

    section "Find all .log files"

    find . -type f -name "*.log" \
        || fail "Find operation failed"

    section "Number of .txt files"

    find . -type f -name "*.txt" | wc -l \
        || fail "File counting failed"

    section "Number of .log files"

    find . -type f -name "*.log" | wc -l \
        || fail "File counting failed"

} | tee -a "$REPORT" || fail "Find section failed"

# ---------- Grep Operations ----------

{
    section "ERROR lines with line numbers"

    search_text -n -- "ERROR" "$LOG"

    section "Count of each log level"

    for level in ERROR WARNING INFO; do

        count=$(grep -c -- "$level" "$LOG")
        status=$?

        if [ "$status" -gt 1 ]; then
            fail "Could not count $level lines"
        fi

        echo "$level: $count"

    done

    section "Case-insensitive search for database"

    search_text -i -- "database" "$LOG"

    section "ERROR or WARNING lines"

    search_text -E -- "ERROR|WARNING" "$LOG"

    section "Custom search pattern: $PATTERN"

    search_text -Fn -- "$PATTERN" "$LOG"

    section "Search multiple files under logs/"

    search_text -rFn -- "$PATTERN" logs/

    section "Names of files containing the pattern"

    search_text -rlF -- "$PATTERN" .

} | tee -a "$REPORT" || fail "Grep section failed"

# ---------- Head and Tail ----------

{
    section "First 3 lines"

    head -n 3 "$LOG" \
        || fail "Head operation failed"

    section "Last 3 lines"

    tail -n 3 "$LOG" \
        || fail "Tail operation failed"

} | tee -a "$REPORT" || fail "Head and tail section failed"

# ---------- Sort and Uniq ----------

{
    section "Sorted log messages"

    sort "$LOG" \
        || fail "Sort operation failed"

    section "Most frequent messages"

    sort "$LOG" | uniq -c | sort -nr \
        || fail "Frequency counting failed"

    section "Repeated lines only"

    sort "$LOG" | uniq -d \
        || fail "Duplicate detection failed"

} | tee -a "$REPORT" || fail "Sort and uniq section failed"

# ---------- WC and Pipes ----------

{
    section "Total number of lines in the log"

    wc -l < "$LOG" \
        || fail "Line counting failed"

    section "ERROR lines counted using a pipe"

    # Demonstrate pipes as required by Task 4.2.
    # shellcheck disable=SC2126
    grep -- "ERROR" "$LOG" | wc -l

    pipeline_status=("${PIPESTATUS[@]}")

    if [ "${pipeline_status[0]}" -gt 1 ] ||
       [ "${pipeline_status[1]}" -ne 0 ]; then
        fail "Pipeline counting failed"
    fi

} | tee -a "$REPORT" || fail "WC section failed"

# ---------- Final Verification ----------

echo

if [ -f "$REPORT" ] && [ -s "$REPORT" ]; then

    echo "[OK] Report generated successfully"
    echo "Report saved to: $REPORT"

else

    fail "Report is missing or empty"

fi

echo
echo "=== Script 2 finished successfully ==="

exit 0
