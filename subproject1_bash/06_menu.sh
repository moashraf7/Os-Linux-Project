#!/bin/bash

# =============================================================
# Script 6: Interactive Menu
# Task 4.6 - Operating Systems Project
#
# Features:
#   - Integration of Scripts 01 to 05
#   - Interactive and direct execution modes
#   - Variables, conditions, loops and functions
#   - Positional arguments and input validation
#   - Exit status handling
#   - Confirmation before sensitive operations
#   - Restricted backup and restore paths
#   - Persistent operation logging
#   - Signal handling
# =============================================================

set -o pipefail

# -------------------------------------------------------------
# Project paths and variables
# -------------------------------------------------------------

SCRIPT_PATH=$(realpath -- "${BASH_SOURCE[0]}") || exit 1
SCRIPT_DIR=$(dirname -- "$SCRIPT_PATH") || exit 1

SANDBOX="$SCRIPT_DIR/sandbox"
BACKUP_DIR="$SCRIPT_DIR/backups"
REPORT_DIR="$SCRIPT_DIR/reports"

REPORT="$REPORT_DIR/06_menu_report.txt"

CHOICE=""
INPUT=""
TASK_STATUS=0
SESSION_STARTED=0

# -------------------------------------------------------------
# Error handling
# -------------------------------------------------------------

fail() {
    echo "[FAIL] $1" >&2
    exit 1
}

# -------------------------------------------------------------
# Safe directory creation
# -------------------------------------------------------------

make_dir() {
    if [ -L "$1" ]; then
        fail "Symbolic link is not allowed: $1"

    elif [ -d "$1" ]; then
        return 0

    elif [ -e "$1" ]; then
        fail "Path is not a directory: $1"

    elif mkdir -p -- "$1"; then
        return 0

    else
        fail "Could not create directory: $1"
    fi
}

# -------------------------------------------------------------
# Report protection
# -------------------------------------------------------------

check_report() {
    local links

    if [ -L "$REPORT" ]; then
        fail "Report cannot be a symbolic link"

    elif [ -e "$REPORT" ] && [ ! -f "$REPORT" ]; then
        fail "Report path is not a regular file"

    elif [ -f "$REPORT" ]; then
        links=$(stat -c '%h' -- "$REPORT") ||
            fail "Could not inspect report"

        if [ "$links" -ne 1 ]; then
            fail "Hard-linked report is not allowed"
        fi
    fi
}

# -------------------------------------------------------------
# Operation logging
# -------------------------------------------------------------

log_event() {
    local timestamp

    check_report

    timestamp=$(date '+%Y-%m-%d %H:%M:%S') ||
        fail "Could not retrieve timestamp"

    printf '[%s] %s\n' "$timestamp" "$1" \
        >> "$REPORT" ||
        fail "Could not write operation report"
}

# -------------------------------------------------------------
# Initialize persistent report
# -------------------------------------------------------------

initialize_report() {
    make_dir "$SANDBOX"
    make_dir "$BACKUP_DIR"
    make_dir "$REPORT_DIR"

    check_report

    if [ ! -e "$REPORT" ]; then

        if ! (
            umask 077
            set -o noclobber

            cat > "$REPORT" <<'REPORT_HEADER'
INTERACTIVE MENU REPORT
=======================

Design Decisions and Limitations:

- This report is a persistent operation log.
- New sessions append events to the existing report.
- Previous session history is intentionally preserved.
- The menu delegates tasks to Scripts 01 through 05.
- Child script exit statuses are recorded.
- Custom backup sources are restricted to sandbox folders.
- Restore archives are restricted to the backups directory.
- Confirmations are read from standard input.
- Redirected input may also be consumed by child scripts.
- Interactive session exit status does not summarize
  all previous task failures.
- The menu does not provide complete security isolation.

Session History
===============

REPORT_HEADER
        ); then
            fail "Could not create menu report"
        fi
    fi

    chmod 600 -- "$REPORT" ||
        fail "Could not protect report permissions"

    log_event "Menu session started"

    SESSION_STARTED=1
}

# -------------------------------------------------------------
# Session termination and signal handling
# -------------------------------------------------------------

# Invoked indirectly by the EXIT trap.
# shellcheck disable=SC2329
finish_session() {
    local status="$1"

    # Prevent repeated execution of the EXIT trap.
    trap - EXIT

    if [ "$SESSION_STARTED" -eq 1 ]; then

        SESSION_STARTED=0

        log_event "Menu session ended (exit status $status)"

        echo
        echo "Operation report: $REPORT"
        echo "Goodbye"
    fi
}

# Invoked indirectly by signal traps.
# shellcheck disable=SC2329
handle_signal() {
    local signal_name="$1"
    local status="$2"

    echo
    echo "[INFO] Menu received signal: $signal_name"

    if [ "$SESSION_STARTED" -eq 1 ]; then
        log_event "Menu interrupted by $signal_name"
    fi

    exit "$status"
}

trap 'finish_session "$?"' EXIT
trap 'handle_signal INT 130' INT
trap 'handle_signal TERM 143' TERM

# -------------------------------------------------------------
# Display help
# -------------------------------------------------------------

show_help() {
    cat <<'HELP'

Usage:

  bash 06_menu.sh
  bash 06_menu.sh <option>
  bash 06_menu.sh --help

Examples:

  bash 06_menu.sh
  bash 06_menu.sh 3
  bash 06_menu.sh 4
  bash 06_menu.sh 7

Available options:

  1 - Files and Directories
  2 - Searching and Text Processing
  3 - Permissions and Users
  4 - System Information
  5 - Create Backup
  6 - Restore Selected File
  7 - Backup and Restore Demo
  8 - Help
  0 - Exit

Exit statuses:

  0   - Successful task or normal menu exit
  1   - Operation failure or invalid input
  2   - Menu operation cancelled or input ended
  130 - Interrupted by SIGINT (Ctrl+C)
  143 - Terminated by SIGTERM

Other statuses may be returned by child scripts.

A child script may also return status 2 for its own errors.

Execution modes:

  Interactive mode:
    Failed or cancelled tasks do not close the menu.
    Normal menu termination returns status 0.

  Direct mode:
    The selected task's exit status is returned.

Safety design:

  - Tasks are delegated to existing project scripts.
  - File operations use designated project workspaces.
  - Custom backup sources must be inside the sandbox.
  - Archives must be inside the project backups directory.
  - Deletion-related operations require confirmation.
  - Restoration requires explicit confirmation.
  - Existing source files are not overwritten by restoration.
  - Child script exit statuses are checked.

Input and reporting:

  - Ctrl+D closes the interactive menu gracefully.
  - Ctrl+C interrupts the menu.
  - SIGTERM terminates the menu.
  - Confirmations are read from standard input.
  - Child scripts may consume additional input.
  - Interactive prompts may not appear with redirected input.
  - File management should be tested interactively.
  - Operation results are appended to the menu report.
  - Previous session history is intentionally preserved.

HELP
}

# -------------------------------------------------------------
# Display interactive menu
# -------------------------------------------------------------

show_menu() {
    echo
    echo "========================================"
    echo "     OS PROJECT - INTERACTIVE MENU"
    echo "========================================"
    echo
    echo "1. Files and Directories"
    echo "2. Searching and Text Processing"
    echo "3. Permissions and Users"
    echo "4. System Information"
    echo "5. Create Backup"
    echo "6. Restore Selected File"
    echo "7. Backup and Restore Demo"
    echo "8. Help"
    echo "0. Exit"
    echo
    echo "========================================"
}

# -------------------------------------------------------------
# Validate simple names
# -------------------------------------------------------------

valid_name() {
    local name="$1"

    case "$name" in
        ""|.|..|/*|*/*|-*)
            echo "[FAIL] Invalid name" >&2
            return 1
            ;;
    esac

    if [[ ! "$name" =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.-]*$ ]]; then
        echo "[FAIL] Unsupported characters in name" >&2
        return 1
    fi

    return 0
}

# -------------------------------------------------------------
# Read user input
# -------------------------------------------------------------

read_input() {
    INPUT=""

    printf '%s' "$1"

    if ! IFS= read -r INPUT; then
        echo
        echo "[INFO] End of input"
        return 1
    fi

    return 0
}

# -------------------------------------------------------------
# Explicit confirmation
# -------------------------------------------------------------

confirm_action() {
    local answer

    printf '%s Type yes to confirm: ' "$1"

    if ! IFS= read -r answer; then
        echo
        echo "[INFO] Operation cancelled"
        return 1
    fi

    if [ "$answer" != "yes" ]; then
        echo "[INFO] Operation cancelled"
        return 1
    fi

    return 0
}

# -------------------------------------------------------------
# Execute an existing project script
# -------------------------------------------------------------

run_script() {
    local script_name="$1"
    local script_path
    local status

    shift

    script_path="$SCRIPT_DIR/$script_name"

    if [ -L "$script_path" ]; then
        echo "[FAIL] Script symbolic link is not allowed" >&2

        log_event "$script_name rejected: symbolic link"

        return 1
    fi

    if [ ! -f "$script_path" ] || [ ! -r "$script_path" ]; then
        echo "[FAIL] Script missing or unreadable: $script_name" >&2

        log_event "$script_name missing or unreadable"

        return 1
    fi

    echo
    echo "----------------------------------------"
    echo "Running: $script_name"
    echo "----------------------------------------"

    log_event "Started: $script_name"

    if bash "$script_path" "$@"; then

        echo
        echo "[OK] Task completed successfully"

        log_event "Success: $script_name (exit status 0)"

        return 0

    else

        status=$?

        echo
        echo "[FAIL] Task failed with exit status: $status" >&2

        log_event "Failure: $script_name (exit status $status)"

        return "$status"
    fi
}

# -------------------------------------------------------------
# Option 1: Files and directories
# -------------------------------------------------------------

files_task() {
    echo "This task creates and manages demonstration files."
    echo "It includes interactive deletion of designated test files."

    if ! confirm_action "Run file management task?"; then
        log_event "File management cancelled"
        return 2
    fi

    run_script "01_files_dirs.sh"
}

# -------------------------------------------------------------
# Option 2: Searching and text processing
# -------------------------------------------------------------

search_task() {
    local pattern

    if ! read_input "Enter search pattern [ERROR]: "; then
        log_event "Search task cancelled: end of input"
        return 2
    fi

    pattern="${INPUT:-ERROR}"

    run_script "02_search_text.sh" "$pattern"
}

# -------------------------------------------------------------
# Option 3: Permissions and users
# -------------------------------------------------------------

permissions_task() {
    echo "This task demonstrates permissions on test files."
    echo "System accounts are not modified."

    run_script "03_permissions_users.sh" --explain-users
}

# -------------------------------------------------------------
# Option 4: System information
# -------------------------------------------------------------

system_task() {
    run_script "04_system_info.sh"
}

# -------------------------------------------------------------
# Option 5: Create backup
# -------------------------------------------------------------

backup_task() {
    local source_name
    local source_path
    local resolved_source
    local resolved_sandbox

    echo
    echo "Available sandbox directories:"

    if ! find "$SANDBOX" \
        -mindepth 1 \
        -maxdepth 1 \
        -type d \
        -printf '%f\n'; then

        echo "[FAIL] Could not display sandbox directories" >&2
        return 1
    fi

    if ! read_input "Source folder name [default demo]: "; then
        log_event "Backup task cancelled: end of input"
        return 2
    fi

    source_name="$INPUT"

    if [ -z "$source_name" ]; then
        run_script "05_backup.sh"
        return $?
    fi

    valid_name "$source_name" || return 1

    source_path="$SANDBOX/$source_name"

    if [ -L "$source_path" ]; then
        echo "[FAIL] Source symbolic link is not allowed" >&2
        return 1
    fi

    if [ ! -d "$source_path" ]; then
        echo "[FAIL] Source directory does not exist" >&2
        return 1
    fi

    resolved_source=$(realpath -- "$source_path") || {
        echo "[FAIL] Could not resolve source path" >&2
        return 1
    }

    resolved_sandbox=$(realpath -- "$SANDBOX") || {
        echo "[FAIL] Could not resolve sandbox path" >&2
        return 1
    }

    case "$resolved_source/" in
        "$resolved_sandbox/"*)
            ;;
        *)
            echo "[FAIL] Source must be inside the sandbox" >&2
            return 1
            ;;
    esac

    run_script "05_backup.sh" "$resolved_source"
}

# -------------------------------------------------------------
# Option 6: Restore selected file
# -------------------------------------------------------------

restore_task() {
    local archive_name
    local archive_path
    local member
    local links

    echo
    echo "Available backup archives:"

    if ! find "$BACKUP_DIR" \
        -maxdepth 1 \
        -type f \
        -name '*.tar.gz' \
        -printf '%f\n'; then

        echo "[FAIL] Could not display backup archives" >&2
        return 1
    fi

    if ! read_input "Enter archive filename: "; then
        log_event "Restore task cancelled: end of input"
        return 2
    fi

    archive_name="$INPUT"

    valid_name "$archive_name" || return 1

    case "$archive_name" in
        *.tar.gz)
            ;;
        *)
            echo "[FAIL] Archive must end with .tar.gz" >&2
            return 1
            ;;
    esac

    archive_path="$BACKUP_DIR/$archive_name"

    if [ -L "$archive_path" ]; then
        echo "[FAIL] Archive symbolic link is not allowed" >&2
        return 1
    fi

    if [ ! -f "$archive_path" ]; then
        echo "[FAIL] Backup archive does not exist" >&2
        return 1
    fi

    links=$(stat -c '%h' -- "$archive_path") || {
        echo "[FAIL] Could not inspect archive" >&2
        return 1
    }

    if [ "$links" -ne 1 ]; then
        echo "[FAIL] Hard-linked archive is not allowed" >&2
        return 1
    fi

    echo
    echo "Archive contents:"

    if ! tar -tzf "$archive_path"; then
        echo "[FAIL] Archive is corrupted or unreadable" >&2
        return 1
    fi

    if ! read_input "Enter complete member name: "; then
        log_event "Restore task cancelled: end of input"
        return 2
    fi

    member="$INPUT"

    if [ -z "$member" ]; then
        echo "[FAIL] Member name cannot be empty" >&2
        return 1
    fi

    echo
    echo "Archive: $archive_name"
    echo "Member: $member"
    echo "Restoration uses a new sandbox directory."

    if ! confirm_action "Restore selected file?"; then
        log_event "Restoration cancelled"
        return 2
    fi

    run_script "05_backup.sh" \
        --restore "$archive_path" "$member"
}

# -------------------------------------------------------------
# Option 7: Backup and restore demo
# -------------------------------------------------------------

demo_task() {
    echo "This task creates a backup and restores a demo file."

    if ! confirm_action "Run backup and restore demo?"; then
        log_event "Backup demo cancelled"
        return 2
    fi

    run_script "05_backup.sh" --demo
}

# -------------------------------------------------------------
# Execute selected option
# -------------------------------------------------------------

execute_choice() {
    case "$1" in
        1) files_task ;;
        2) search_task ;;
        3) permissions_task ;;
        4) system_task ;;
        5) backup_task ;;
        6) restore_task ;;
        7) demo_task ;;
        8) show_help ;;
        0) return 0 ;;

        *)
            echo "[FAIL] Invalid option: $1" >&2
            return 1
            ;;
    esac
}

# -------------------------------------------------------------
# Validate menu option
# -------------------------------------------------------------

valid_choice() {
    case "$1" in
        0|1|2|3|4|5|6|7|8)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# -------------------------------------------------------------
# Execute and record selected task
# -------------------------------------------------------------

process_choice() {
    local selected="$1"
    local status

    log_event "Selected option: $selected"

    execute_choice "$selected"

    status=$?

    log_event "Option $selected finished with status $status"

    return "$status"
}

# -------------------------------------------------------------
# Display task exit status
# -------------------------------------------------------------

show_task_status() {
    local status="$1"

    echo

    case "$status" in
        0)
            echo "Task exit status: 0 (Success)"
            ;;

        1)
            echo "Task exit status: 1 (Failure)"
            ;;

        2)
            echo "Task exit status: 2 (Cancelled, end of input or child error)"
            ;;

        130)
            echo "Task exit status: 130 (Interrupted)"
            ;;

        143)
            echo "Task exit status: 143 (Terminated)"
            ;;

        *)
            echo "Task exit status: $status (Child script status)"
            ;;
    esac
}

# -------------------------------------------------------------
# Interactive menu loop
# -------------------------------------------------------------

interactive_menu() {
    while true; do

        show_menu

        if ! read_input "Enter your choice: "; then
            log_event "Menu closed by end of input"
            break
        fi

        CHOICE="$INPUT"

        if [ -z "$CHOICE" ]; then
            echo "[FAIL] Please enter a menu option" >&2

            log_event "Empty menu input"

            continue
        fi

        if ! valid_choice "$CHOICE"; then
            echo "[FAIL] Invalid option: $CHOICE" >&2
            echo "Please enter a number from 0 to 8."

            log_event "Invalid menu option"

            continue
        fi

        if [ "$CHOICE" = "0" ]; then
            log_event "User selected exit"
            break
        fi

        process_choice "$CHOICE"

        TASK_STATUS=$?

        show_task_status "$TASK_STATUS"

    done

    return 0
}

# -------------------------------------------------------------
# Validate command-line arguments
# -------------------------------------------------------------

if [ "$#" -gt 1 ]; then
    show_help
    fail "Too many arguments"
fi

if [ "$#" -eq 1 ]; then

    if [ "$1" = "--help" ]; then
        show_help || exit 1
        exit 0
    fi

    valid_choice "$1" ||
        fail "Invalid command-line option: $1"
fi

# -------------------------------------------------------------
# Main execution
# -------------------------------------------------------------

echo "=== Script 6: Interactive Menu ==="

initialize_report

if [ "$#" -eq 1 ]; then

    # Direct execution using a positional argument.

    CHOICE="$1"

    echo "Direct execution mode"
    echo "Selected option: $CHOICE"

    if [ "$CHOICE" = "0" ]; then

        TASK_STATUS=0

        log_event "Direct exit requested"

    else

        process_choice "$CHOICE"

        TASK_STATUS=$?

    fi

    show_task_status "$TASK_STATUS"

else

    # Interactive execution mode.

    interactive_menu

    TASK_STATUS=$?

fi

exit "$TASK_STATUS"
