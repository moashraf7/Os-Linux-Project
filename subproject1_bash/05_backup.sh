#!/bin/bash

# =============================================================
# Script 5: Backup and Restore
# Task 4.5 - Operating Systems Project
#
# Features:
#   - Compressed backups using tar
#   - Unique archive names
#   - Archive verification and SHA-256 checksum
#   - Selective file restoration
#   - Protection against accidental overwriting
#   - Demo mode with content comparison
#   - Separate reports for each operation mode
# =============================================================

set -o pipefail

# -------------------------------------------------------------
# Project paths
# -------------------------------------------------------------

SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"

SANDBOX="$SCRIPT_DIR/sandbox"
SOURCE_DEMO="$SANDBOX/os_lab_backup_source"

BACKUP_DIR="$SCRIPT_DIR/backups"
RESTORE_DIR="$SANDBOX/os_lab_restored"
REPORT_DIR="$SCRIPT_DIR/reports"

REPORT=""

TEMP_REPORT=""
TEMP_ARCHIVE=""
TEMP_RESTORE_FILE=""

ARCHIVE=""
RESTORED_FILE=""
SOURCE=""
MODE=""

# -------------------------------------------------------------
# Error handling
# -------------------------------------------------------------

fail() {

    echo "[FAIL] $1" >&2

    exit 1

}

# -------------------------------------------------------------
# Temporary file cleanup
# -------------------------------------------------------------

# Invoked indirectly by the EXIT trap.
# shellcheck disable=SC2329
cleanup() {

    local file

    for file in "$TEMP_REPORT" \
                "$TEMP_ARCHIVE" \
                "$TEMP_RESTORE_FILE"; do

        if [ -n "$file" ] && [ -f "$file" ]; then

            if ! rm -f -- "$file"; then

                echo "[WARNING] Could not remove temporary file: $file" >&2

            fi

        fi

    done

}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# -------------------------------------------------------------
# Display usage
# -------------------------------------------------------------

show_usage() {

    cat <<'USAGE'
Usage:

  bash 05_backup.sh
  bash 05_backup.sh <source_directory>
  bash 05_backup.sh --restore <archive> <member>
  bash 05_backup.sh --demo
  bash 05_backup.sh --help

Examples:

  bash 05_backup.sh --demo

  bash 05_backup.sh sandbox/os_lab_backup_source

  bash 05_backup.sh --restore backups/backup_NAME.tar.gz \
      os_lab_backup_source/data.txt

  bash 05_backup.sh --restore backups/backup_NAME.tar.gz \
      os_lab_backup_source/sub/more.txt

Notes:

  Use the complete member name stored inside the archive.

  Use tar -tzf ARCHIVE to display available members.

  Archives must be inside the project backups directory.

  Each restoration creates a separate destination under:

      sandbox/os_lab_restored/

  Only one regular file can be restored per operation.

  Restored files contain the original file contents,
  but original permissions and timestamps are not restored.

  Reports are stored separately for backup, restore and demo.
USAGE

}

# -------------------------------------------------------------
# Safe directory creation
# -------------------------------------------------------------

make_dir() {

    if [ -L "$1" ]; then

        fail "Symbolic link is not allowed: $1"

    elif [ -d "$1" ]; then

        echo "[SKIP] Directory already exists: $1"

    elif [ -e "$1" ]; then

        fail "Path is not a directory: $1"

    elif mkdir -p -- "$1"; then

        echo "[OK] Directory created: $1"

    else

        fail "Could not create directory: $1"

    fi

}

# -------------------------------------------------------------
# Check regular files
# -------------------------------------------------------------

check_file() {

    local links

    if [ -L "$1" ]; then

        fail "Symbolic link is not allowed: $1"

    elif [ -e "$1" ] && [ ! -f "$1" ]; then

        fail "Path is not a regular file: $1"

    elif [ -f "$1" ]; then

        links=$(stat -c '%h' -- "$1") ||
            fail "Could not inspect file: $1"

        if [ "$links" -ne 1 ]; then

            fail "Hard-linked file is not allowed: $1"

        fi

    fi

}

# -------------------------------------------------------------
# Report functions
# -------------------------------------------------------------

log_message() {

    printf '%s\n' "$1" |
        tee -a "$TEMP_REPORT" ||
        fail "Could not write report"

}

section() {

    log_message ""
    log_message "=== $1 ==="

}

initialize_report() {

    local generated_on

    REPORT="$REPORT_DIR/05_backup_report_${MODE}.txt"

    check_file "$REPORT"

    TEMP_REPORT=$(mktemp \
        "$REPORT_DIR/.05_backup_report_${MODE}.XXXXXX") ||
        fail "Could not create temporary report"

    generated_on=$(date) ||
        fail "Could not retrieve date"

    log_message "BACKUP AND RESTORE REPORT"
    log_message "========================="
    log_message "Generated on: $generated_on"
    log_message "Mode: $MODE"

}

# -------------------------------------------------------------
# Document design decisions and limitations
# -------------------------------------------------------------

document_limitations() {

    section "Design Decisions and Limitations"

    cat >> "$TEMP_REPORT" <<'TXT' || fail "Could not write design limitations"

Backup design:

- Backups use compressed tar archives.
- Archive names contain a timestamp and a unique suffix.
- Existing backup archives are not overwritten.
- Archives are stored inside the project backups directory.
- Archive files use permissions 600.
- Symbolic links and hard-linked source files are rejected.
- Only regular files and directories are supported.
- Overlapping source and output directories are rejected.
- The root directory cannot be used as a backup source.

Restore design:

- Archives must be inside the project backups directory.
- Restoration supports one regular file per operation.
- The complete member name must be supplied.
- Member paths are restricted to simple supported characters.
- Absolute paths and parent-directory references are rejected.
- Each restoration uses a new destination directory.
- Existing source files are not overwritten.
- Restored file contents are preserved.
- Original permissions and timestamps are not restored.
- Restored files use permissions 600.

Verification:

- tar -tzf checks whether the archive can be read.
- SHA-256 records the archive checksum.
- A recorded checksum must be compared with a trusted
  reference checksum to detect subsequent changes.
- Archive readability does not guarantee authenticity.
- Demo mode uses cmp to verify restored file contents.
- The source should remain unchanged during backup.

Reporting:

- Separate reports are maintained for each operation mode.
- Each report represents the latest successful operation.
- Failed operations do not replace previous reports.
- Temporary files are cleaned up during normal error handling.
- An empty restore directory may remain after a failed restore.

TXT

    log_message "[OK] Design decisions documented"

}

# -------------------------------------------------------------
# Finalize report
# -------------------------------------------------------------

finish_report() {

    document_limitations

    section "Operation Summary"

    log_message "Mode: $MODE"
    log_message "Operation completed successfully."
    log_message "Existing source files were not overwritten."
    log_message "Report represents the latest successful operation of this mode."

    if [ ! -s "$TEMP_REPORT" ]; then

        fail "Temporary report is empty"

    fi

    chmod 600 -- "$TEMP_REPORT" ||
        fail "Could not set report permissions"

    check_file "$REPORT"

    if [ -f "$REPORT" ]; then

        echo "[INFO] Replacing previous $MODE report"

    fi

    mv -fT -- "$TEMP_REPORT" "$REPORT" ||
        fail "Could not save final report"

    TEMP_REPORT=""

    if [ ! -f "$REPORT" ] || [ ! -s "$REPORT" ]; then

        fail "Final report is missing or empty"

    fi

    echo "[OK] Report generated successfully"
    echo "Report saved to: $REPORT"

}

# -------------------------------------------------------------
# Create demonstration source
# -------------------------------------------------------------

create_demo_source() {

    make_dir "$SOURCE_DEMO"
    make_dir "$SOURCE_DEMO/sub"

    check_file "$SOURCE_DEMO/data.txt"
    check_file "$SOURCE_DEMO/sub/more.txt"

    if [ ! -e "$SOURCE_DEMO/data.txt" ]; then

        if ! (
            set -o noclobber

            printf '%s\n' "Important data" \
                > "$SOURCE_DEMO/data.txt"
        ); then

            fail "Could not create data.txt"

        fi

        log_message "[OK] Demo file created: data.txt"

    else

        log_message "[SKIP] Demo file already exists: data.txt"

    fi

    if [ ! -e "$SOURCE_DEMO/sub/more.txt" ]; then

        if ! (
            set -o noclobber

            printf '%s\n' "Second file" \
                > "$SOURCE_DEMO/sub/more.txt"
        ); then

            fail "Could not create more.txt"

        fi

        log_message "[OK] Demo file created: sub/more.txt"

    else

        log_message "[SKIP] Demo file already exists: sub/more.txt"

    fi

    SOURCE="$SOURCE_DEMO"

}

# -------------------------------------------------------------
# Check overlapping directories
# -------------------------------------------------------------

check_overlap() {

    local source_path="$1"
    local target_path="$2"

    case "$target_path/" in

        "$source_path/"*)

            fail "Output directory is inside the source: $target_path"

            ;;

    esac

    case "$source_path/" in

        "$target_path/"*)

            fail "Source is inside an output directory: $target_path"

            ;;

    esac

}

# -------------------------------------------------------------
# Validate backup source
# -------------------------------------------------------------

validate_source() {

    local invalid_entry
    local output_path
    local resolved_output

    # Remove trailing slashes before checking symbolic links.

    while [[ "$SOURCE" != "/" && "$SOURCE" == */ ]]; do

        SOURCE="${SOURCE%/}"

    done

    if [ -L "$SOURCE" ]; then

        fail "Source symbolic link is not allowed: $SOURCE"

    fi

    if [ ! -e "$SOURCE" ]; then

        fail "Source directory does not exist: $SOURCE"

    fi

    if [ ! -d "$SOURCE" ]; then

        fail "Source path is not a directory: $SOURCE"

    fi

    SOURCE=$(realpath -- "$SOURCE") ||
        fail "Could not resolve source directory"

    if [ "$SOURCE" = "/" ]; then

        fail "Backing up the root directory is not allowed"

    fi

    # Reject overlapping source and output directories.

    for output_path in "$BACKUP_DIR" \
                       "$RESTORE_DIR" \
                       "$REPORT_DIR"; do

        resolved_output=$(realpath -- "$output_path") ||
            fail "Could not resolve output directory"

        check_overlap "$SOURCE" "$resolved_output"

    done

    # Accept regular files and directories only.
    # Reject symbolic links and special files.

    invalid_entry=$(find "$SOURCE" \
        ! -type d ! -type f -print -quit) ||
        fail "Could not inspect source directory"

    if [ -n "$invalid_entry" ]; then

        fail "Unsupported source entry: $invalid_entry"

    fi

    # Reject hard-linked source files.

    invalid_entry=$(find "$SOURCE" \
        -type f -links +1 -print -quit) ||
        fail "Could not inspect source file links"

    if [ -n "$invalid_entry" ]; then

        fail "Hard-linked source file is not allowed: $invalid_entry"

    fi

    log_message "[OK] Source directory validated"

}

# -------------------------------------------------------------
# Create and verify backup
# -------------------------------------------------------------

create_backup() {

    local stamp
    local source_name
    local source_parent
    local archive_size
    local checksum
    local archive_mode

    section "Backup Operation"

    validate_source

    source_name=$(basename -- "$SOURCE") ||
        fail "Could not determine source name"

    source_parent=$(dirname -- "$SOURCE") ||
        fail "Could not determine source parent"

    stamp=$(date +%Y%m%d_%H%M%S) ||
        fail "Could not generate backup timestamp"

    # Reserve a unique archive filename.
    # mktemp prevents same-second filename collisions.

    TEMP_ARCHIVE=$(mktemp \
        "$BACKUP_DIR/backup_${stamp}_XXXXXX.tar.gz") ||
        fail "Could not reserve unique archive name"

    log_message "Source: $SOURCE"
    log_message "Archive: $TEMP_ARCHIVE"

    if tar -czf "$TEMP_ARCHIVE" \
        -C "$source_parent" -- "$source_name"; then

        log_message "[OK] Compressed backup created"

    else

        fail "Backup creation failed"

    fi

    section "Archive Verification"

    if tar -tzf "$TEMP_ARCHIVE" >/dev/null; then

        log_message "[OK] Archive is readable"

    else

        fail "Archive verification failed"

    fi

    if [ ! -s "$TEMP_ARCHIVE" ]; then

        fail "Backup archive is empty"

    fi

    # Protect archive contents.

    chmod 600 -- "$TEMP_ARCHIVE" ||
        fail "Could not set archive permissions"

    archive_mode=$(stat -c '%a' -- "$TEMP_ARCHIVE") ||
        fail "Could not inspect archive permissions"

    if [ "$archive_mode" != "600" ]; then

        fail "Unexpected archive permissions: $archive_mode"

    fi

    archive_size=$(stat -c '%s' -- "$TEMP_ARCHIVE") ||
        fail "Could not determine archive size"

    checksum=$(sha256sum -- "$TEMP_ARCHIVE") ||
        fail "Could not calculate archive checksum"

    log_message "Archive size: $archive_size bytes"
    log_message "Archive permissions: $archive_mode"
    log_message "SHA-256: $checksum"

    section "Archive Contents"

    tar -tzf "$TEMP_ARCHIVE" |
        tee -a "$TEMP_REPORT" ||
        fail "Could not display archive contents"

    # Keep the archive after successful verification.

    ARCHIVE="$TEMP_ARCHIVE"
    TEMP_ARCHIVE=""

    log_message "[OK] Backup verified successfully"
    log_message "Backup saved to: $ARCHIVE"

}

# -------------------------------------------------------------
# Validate requested archive member
# -------------------------------------------------------------

validate_member() {

    local member="$1"

    case "$member" in

        ""|/*|-*|*/|*//*)

            fail "Invalid archive member path: $member"

            ;;

    esac

    case "/$member/" in

        */../*|*/./*)

            fail "Unsafe archive member path: $member"

            ;;

    esac

    # Restrict member names to simple educational paths.

    if [[ ! "$member" =~ ^[a-zA-Z0-9_./-]+$ ]]; then

        fail "Unsupported characters in archive member name"

    fi

}

# -------------------------------------------------------------
# Restore one selected regular file
# -------------------------------------------------------------

restore_file() {

    local archive="$1"
    local member="$2"

    local archive_path
    local archive_root
    local member_info
    local stamp
    local destination
    local filename
    local restored_mode
    local restored_size

    section "Restore Operation"

    check_file "$archive"

    if [ ! -f "$archive" ]; then

        fail "Backup archive does not exist: $archive"

    fi

    archive_path=$(realpath -- "$archive") ||
        fail "Could not resolve archive path"

    archive_root=$(realpath -- "$BACKUP_DIR") ||
        fail "Could not resolve backup directory"

    # Restore only archives stored inside backups/.

    case "$archive_path" in

        "$archive_root/"*)

            ;;

        *)

            fail "Archive must be inside the project backup directory"

            ;;

    esac

    validate_member "$member"

    log_message "Archive: $archive_path"
    log_message "Requested member: $member"

    # Verify archive readability before restoration.

    tar -tzf "$archive_path" >/dev/null ||
        fail "Archive is corrupted or unreadable"

    log_message "[OK] Archive verification passed"

    # Inspect the requested member without extracting it.

    member_info=$(tar -tvzf "$archive_path" \
        --no-recursion -- "$member") ||
        fail "Requested member was not found in the archive"

    # A regular file has a leading '-' in verbose tar output.
    # Reject directories, symbolic links and duplicate members.

    if [[ "$member_info" != -* ]] ||
       [[ "$member_info" == *$'\n'* ]]; then

        fail "Requested member must be one regular file"

    fi

    log_message "[OK] Requested regular file found"

    stamp=$(date +%Y%m%d_%H%M%S) ||
        fail "Could not generate restore timestamp"

    # Create a unique destination for every restoration.

    destination=$(mktemp -d \
        "$RESTORE_DIR/restore_${stamp}_XXXXXX") ||
        fail "Could not create unique restore directory"

    log_message "Restore directory: $destination"

    filename=$(basename -- "$member") ||
        fail "Could not determine restored filename"

    RESTORED_FILE="$destination/$filename"

    TEMP_RESTORE_FILE=$(mktemp \
        "$destination/.restore.XXXXXX") ||
        fail "Could not create temporary restore file"

    # Extract only the requested file contents to stdout.
    # tar does not create filesystem paths directly.

    if tar -xOzf "$archive_path" \
        --no-recursion -- "$member" \
        > "$TEMP_RESTORE_FILE"; then

        log_message "[OK] Selected file extracted"

    else

        fail "Could not restore requested file"

    fi

    # Explicitly protect restored file contents.

    chmod 600 -- "$TEMP_RESTORE_FILE" ||
        fail "Could not set restored file permissions"

    # Refuse to overwrite an existing destination.

    if [ -e "$RESTORED_FILE" ] ||
       [ -L "$RESTORED_FILE" ]; then

        fail "Restore destination already exists"

    fi

    # -n prevents overwriting.
    # -T treats the destination as a filename.

    mv -nT -- "$TEMP_RESTORE_FILE" "$RESTORED_FILE" ||
        fail "Could not save restored file"

    # mv -n may return success even when a file is skipped.

    if [ -e "$TEMP_RESTORE_FILE" ]; then

        fail "Restore destination already exists"

    fi

    TEMP_RESTORE_FILE=""

    if [ ! -f "$RESTORED_FILE" ] ||
       [ -L "$RESTORED_FILE" ]; then

        fail "Restored file is missing or invalid"

    fi

    restored_mode=$(stat -c '%a' -- "$RESTORED_FILE") ||
        fail "Could not inspect restored file permissions"

    if [ "$restored_mode" != "600" ]; then

        fail "Unexpected restored file permissions: $restored_mode"

    fi

    restored_size=$(stat -c '%s' -- "$RESTORED_FILE") ||
        fail "Could not determine restored file size"

    log_message "[OK] File restored successfully"
    log_message "Restored file: $RESTORED_FILE"
    log_message "Restored file size: $restored_size bytes"
    log_message "Restored file permissions: $restored_mode"

    log_message "Original permissions and timestamps were not restored."

    # shellcheck disable=SC2012
    ls -lh -- "$RESTORED_FILE" |
        tee -a "$TEMP_REPORT" ||
        fail "Could not display restored file"

}

# -------------------------------------------------------------
# Verify restored file content
# -------------------------------------------------------------

verify_restoration() {

    local original="$1"
    local restored="$2"
    local status

    section "Restoration Verification"

    log_message "Original file: $original"
    log_message "Restored file: $restored"

    cmp -s -- "$original" "$restored"

    status=$?

    case "$status" in

        0)

            log_message "[OK] Original and restored contents are identical"

            ;;

        1)

            fail "Restored file content differs from the original"

            ;;

        *)

            fail "Could not compare original and restored files"

            ;;

    esac

}

# -------------------------------------------------------------
# Validate command-line arguments
# -------------------------------------------------------------

case "${1:-}" in

    --help)

        [ "$#" -eq 1 ] ||
            fail "Invalid number of arguments"

        show_usage ||
            fail "Could not display usage"

        exit 0

        ;;

    --demo)

        [ "$#" -eq 1 ] ||
            fail "Invalid number of arguments for demo mode"

        MODE="demo"

        ;;

    --restore)

        [ "$#" -eq 3 ] ||
            fail "Restore requires an archive and a member name"

        MODE="restore"

        ;;

    -*)

        show_usage

        fail "Unknown option: $1"

        ;;

    *)

        [ "$#" -le 1 ] ||
            fail "Too many arguments"

        MODE="backup"

        if [ "$#" -eq 1 ]; then

            [ -n "$1" ] ||
                fail "Source directory cannot be empty"

            SOURCE="$1"

        else

            SOURCE="$SOURCE_DEMO"

        fi

        ;;

esac

# -------------------------------------------------------------
# Main execution
# -------------------------------------------------------------

echo "=== Script 5: Backup and Restore ==="
echo "Mode: $MODE"

make_dir "$SANDBOX"
make_dir "$BACKUP_DIR"
make_dir "$RESTORE_DIR"
make_dir "$REPORT_DIR"

initialize_report

case "$MODE" in

    backup)

        if [ "$#" -eq 0 ]; then

            section "Demo Source Preparation"

            create_demo_source

        fi

        create_backup

        ;;

    restore)

        restore_file "$2" "$3"

        ;;

    demo)

        section "Demo Source Preparation"

        create_demo_source

        create_backup

        restore_file "$ARCHIVE" \
            "os_lab_backup_source/data.txt"

        verify_restoration \
            "$SOURCE_DEMO/data.txt" \
            "$RESTORED_FILE"

        log_message "[OK] Complete demo finished successfully"

        ;;

esac

finish_report

echo "=== Script 5 finished successfully ==="

exit 0
