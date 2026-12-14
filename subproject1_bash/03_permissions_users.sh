#!/bin/bash

# =============================================================
# Script 3: Permissions and Users (Task 4.3)
#
# Usage:
#   bash 03_permissions_users.sh
#   bash 03_permissions_users.sh --explain-users
#
# Permission and group ownership changes are limited
# to test files inside the project workspace.
#
# System accounts and groups are not modified.
# =============================================================

set -o pipefail

SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
WORK="$SCRIPT_DIR/sandbox/os_lab_perms"
REPORT_DIR="$SCRIPT_DIR/reports"
REPORT="$REPORT_DIR/03_permissions_report.txt"

# -------------------------------------------------------------
# Helper functions
# -------------------------------------------------------------

fail() {
    echo "[FAIL] $1" >&2
    exit 1
}

section() {
    echo
    echo "=== $1 ==="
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

make_file() {

    check_file "$1"

    if [ -f "$1" ]; then
        echo "[SKIP] File already exists: $1"

    elif touch -- "$1"; then
        echo "[OK] File created: $1"

    else
        fail "Could not create file: $1"
    fi
}

change_mode() {

    if [ -L "$2" ]; then
        fail "Refusing to change symbolic link: $2"
    fi

    if [ ! -d "$2" ]; then
        check_file "$2"
    fi

    if chmod -- "$1" "$2"; then
        echo "[OK] chmod $1 $2"
    else
        fail "Could not change permissions: $2"
    fi
}

show_permissions() {

    ls -l -- \
        file_numeric.txt \
        file_symbolic.txt \
        script_demo.sh ||
        fail "Could not display files"

    ls -ld -- shared ||
        fail "Could not display directory"

    echo
    echo "--- Numeric and symbolic permissions ---"
    echo "Format: Numeric (%a) | Symbolic (%A) | Name (%n)"

    stat -c '%a %A %n' -- \
        file_numeric.txt \
        file_symbolic.txt \
        script_demo.sh \
        shared ||
        fail "Stat operation failed"
}

verify_permissions() {

    local entry expected filename actual

    for entry in \
        "600:file_numeric.txt" \
        "700:file_symbolic.txt" \
        "755:script_demo.sh" \
        "750:shared"
    do

        expected="${entry%%:*}"
        filename="${entry#*:}"

        actual=$(stat -c '%a' -- "$filename") ||
            fail "Could not verify $filename"

        if [ "$actual" = "$expected" ]; then
            echo "[OK] $filename: $actual"
        else
            fail "$filename: expected $expected, got $actual"
        fi

    done
}

# -------------------------------------------------------------
# Group ownership demonstration
# -------------------------------------------------------------

demonstrate_group_ownership() {

    local original_group target_group actual_group
    local primary_group group_names group
    local -a available_groups

    section "Group Ownership Demonstration"

    check_file file_numeric.txt

    original_group=$(stat -c '%G' -- file_numeric.txt) ||
        fail "Could not identify original group"

    primary_group=$(id -gn) ||
        fail "Could not identify primary group"

    group_names=$(id -Gn) ||
        fail "Could not retrieve available groups"

    read -r -a available_groups <<< "$group_names"

    target_group="$primary_group"

    # Prefer the primary group if it differs from
    # the original group. Otherwise, find another
    # group that the current user belongs to.

    if [ "$original_group" = "$primary_group" ]; then

        for group in "${available_groups[@]}"; do

            if [ "$group" != "$original_group" ]; then
                target_group="$group"
                break
            fi

        done

    fi

    echo "Available groups: $group_names"
    echo "Original group: $original_group"
    echo "Target group: $target_group"

    echo
    echo "--- Ownership before chgrp ---"

    stat -c '%U:%G %n' -- file_numeric.txt ||
        fail "Could not display initial ownership"

    echo
    echo "--- Apply group ownership ---"

    chgrp -- "$target_group" file_numeric.txt ||
        fail "Could not apply group ownership"

    echo
    echo "--- Ownership after chgrp ---"

    stat -c '%U:%G %n' -- file_numeric.txt ||
        fail "Could not display final ownership"

    actual_group=$(stat -c '%G' -- file_numeric.txt) ||
        fail "Could not verify group ownership"

    if [ "$actual_group" != "$target_group" ]; then
        fail "Group ownership verification failed"
    fi

    echo "[OK] Group ownership verified: $actual_group"

    if [ "$original_group" = "$actual_group" ]; then

        echo "[INFO] No alternative group was selected"
        echo "[INFO] chgrp succeeded without changing the group name"

    else

        echo "[OK] Group changed from $original_group to $actual_group"

    fi

    # Restore the primary group for consistent
    # results during future executions.

    echo
    echo "--- Restore primary group ---"

    chgrp -- "$primary_group" file_numeric.txt ||
        fail "Could not restore primary group"

    actual_group=$(stat -c '%G' -- file_numeric.txt) ||
        fail "Could not verify restored group"

    if [ "$actual_group" != "$primary_group" ]; then
        fail "Primary group restoration failed"
    fi

    echo "[OK] Primary group restored: $actual_group"

    stat -c '%U:%G %n' -- file_numeric.txt ||
        fail "Could not display restored ownership"

    section "Verify Permissions After chgrp"

    verify_permissions
}

# -------------------------------------------------------------
# Validate arguments
# -------------------------------------------------------------

if [ "$#" -gt 1 ]; then
    fail "Too many arguments"
fi

case "${1:-}" in

    "")
        EXPLAIN_USERS=0
        ;;

    --explain-users)
        EXPLAIN_USERS=1
        ;;

    *)
        echo "Usage: bash 03_permissions_users.sh [--explain-users]" >&2
        fail "Invalid argument: $1"
        ;;

esac

# -------------------------------------------------------------
# Create workspace
# -------------------------------------------------------------

echo "=== Script 3: Permissions and Users ==="
echo "Working directory: $WORK"

make_dir "$SCRIPT_DIR/sandbox"
make_dir "$WORK"
make_dir "$WORK/shared"
make_dir "$REPORT_DIR"

cd "$WORK" ||
    fail "Could not enter working directory"

# Validate files before making changes.

for file in \
    file_numeric.txt \
    file_symbolic.txt \
    script_demo.sh \
    "$REPORT"
do
    check_file "$file"
done

# -------------------------------------------------------------
# Create sample files
# -------------------------------------------------------------

section "Create Test Files"

make_file file_numeric.txt
make_file file_symbolic.txt

if [ ! -e script_demo.sh ]; then

    if cat > script_demo.sh <<'DEMO'
#!/bin/bash
echo "Permission demonstration: execution successful"
DEMO
    then
        echo "[OK] Demonstration script created"
    else
        fail "Could not create demonstration script"
    fi

else
    echo "[SKIP] Demonstration script already exists"
fi

# Verify demonstration content before execution.

expected_demo=$'#!/bin/bash\necho "Permission demonstration: execution successful"'

actual_demo=$(cat -- script_demo.sh) ||
    fail "Could not read demonstration script"

if [ "$actual_demo" != "$expected_demo" ]; then
    fail "Demonstration script contains unexpected content"
fi

# -------------------------------------------------------------
# Initialize report
# -------------------------------------------------------------

{
    echo "PERMISSIONS AND USERS REPORT"
    echo "============================"
    echo "Generated on: $(date)"
    echo "Working directory: $WORK"
    echo "Current user: $(whoami)"

} > "$REPORT" ||
    fail "Could not initialize report"

# -------------------------------------------------------------
# Part 1: Permissions
# -------------------------------------------------------------

{

    section "Part 1: Linux Permissions"

    cat <<'TXT'

Permission structure: -rwxr-xr--

Character 1: File type

  - = Regular file
  d = Directory
  l = Symbolic link

Characters 2-4: Owner  (u)
Characters 5-7: Group  (g)
Characters 8-10: Others (o)

Numeric permission values:

  r = Read    = 4
  w = Write   = 2
  x = Execute = 1

Example:

  754 = rwxr-xr--

  Owner  = 7 = rwx
  Group  = 5 = r-x
  Others = 4 = r--

Permissions on regular files:

  r = Read file contents
  w = Modify file contents
  x = Execute the file as a program

Permissions on directories:

  r = List directory entry names
  w = Create, remove or rename directory entries
  x = Traverse the directory and access its entries

Creating or removing entries generally requires
both write (w) and execute (x) permissions
on the parent directory.

The sticky bit restricts entry deletion and
renaming in shared directories such as /tmp.

TXT

    section "Reset Permissions"

    change_mode 644 file_numeric.txt
    change_mode 644 file_symbolic.txt
    change_mode 644 script_demo.sh
    change_mode 755 shared

    section "BEFORE chmod"

    show_permissions

    section "Numeric Permission Changes"

    change_mode 600 file_numeric.txt
    change_mode 755 script_demo.sh

    section "Symbolic Permission Changes"

    change_mode u+x,g-r,o-r file_symbolic.txt
    change_mode u=rwx,g=rx,o= shared

    section "AFTER chmod"

    show_permissions

    section "Verify Expected Permissions"

    verify_permissions

    # ---------------------------------------------------------
    # Test execution permission
    # ---------------------------------------------------------

    section "Verify Execution Permission"

    ./script_demo.sh ||
        fail "Demonstration execution failed"

    echo "[OK] Execute permission verified"

    # ---------------------------------------------------------
    # Test execution denial
    # ---------------------------------------------------------

    section "Verify Execution Denial"

    change_mode 644 script_demo.sh

    ./script_demo.sh 2>/dev/null
    execution_status=$?

    # Restore permissions before evaluating the result.

    change_mode 755 script_demo.sh

    if [ "$execution_status" -eq 126 ]; then
        echo "[OK] Execution denied without execute permission"
    else
        fail "Unexpected execution status: $execution_status"
    fi

    ./script_demo.sh ||
        fail "Execution failed after restoring permissions"

    echo "[OK] Execute permission restored"

    # ---------------------------------------------------------
    # Test read permission denial
    # ---------------------------------------------------------

    section "Verify Read Permission Denial"

    if [ "$(id -u)" -eq 0 ]; then

        echo "[SKIP] Read denial test requires a regular user"

    else

        cat -- file_numeric.txt >/dev/null ||
            fail "Initial read operation failed"

        change_mode 000 file_numeric.txt

        cat -- file_numeric.txt >/dev/null 2>&1
        read_status=$?

        # Restore permissions before evaluating the result.

        change_mode 600 file_numeric.txt

        if [ "$read_status" -ne 0 ]; then
            echo "[OK] Reading denied without read permission"
        else
            fail "File was readable without read permission"
        fi

        cat -- file_numeric.txt >/dev/null ||
            fail "Could not read file after restoring permissions"

        echo "[OK] Read permission restored"

    fi

    section "Final Permission Verification"

    verify_permissions

} | tee -a "$REPORT" ||
    fail "Permission section failed"

# -------------------------------------------------------------
# Part 2: User and group information
# -------------------------------------------------------------

{

    section "Part 2: User and Group Information"

    echo "--- Current username ---"

    whoami ||
        fail "whoami failed"

    echo
    echo "--- User ID and Group IDs ---"

    id ||
        fail "id failed"

    echo
    echo "--- Current user groups ---"

    groups ||
        fail "groups failed"

    echo
    echo "--- Current user account information ---"

    CURRENT_USER=$(whoami) ||
        fail "Could not identify current user"

    getent passwd "$CURRENT_USER" ||
        fail "Could not retrieve user information"

    echo
    echo "--- Primary group information ---"

    PRIMARY_GROUP=$(id -gn) ||
        fail "Could not identify primary group"

    getent group "$PRIMARY_GROUP" ||
        fail "Could not retrieve group information"

    echo
    echo "--- File ownership ---"

    stat -c 'Owner: %U | Group: %G | File: %n' -- \
        file_numeric.txt \
        file_symbolic.txt \
        script_demo.sh \
        shared ||
        fail "Could not retrieve ownership"

    demonstrate_group_ownership

} | tee -a "$REPORT" ||
    fail "User information section failed"

# -------------------------------------------------------------
# Part 3: User administration concepts
# -------------------------------------------------------------

{

    section "Part 3: User Administration"

    echo "Administrative execution policy:"
    echo "System accounts and groups are not modified."
    echo "Reason: Avoid modifying host system accounts."
    echo "Group ownership is demonstrated on test files."
    echo "Account creation and removal are not tested."
    echo "Account modification requires a dedicated lab environment."

    if [ "$EXPLAIN_USERS" -eq 0 ]; then

        echo
        echo "[SKIP] Optional administration explanation"
        echo "Use --explain-users to display administration concepts."

    else

        cat <<'TXT'

Linux user administration commands:

groupadd
  Creates a new group.

useradd
  Creates a new user account.

usermod
  Modifies an existing user account.

userdel
  Removes a user account.

groupdel
  Removes a group.

id
  Displays user and group identifiers.

groups
  Displays group memberships.

getent
  Retrieves account and group information.

chgrp
  Changes the group ownership of a file.
  A regular file owner can generally assign
  a group they belong to.

chown
  Changes file ownership.
  Changing the owner to another user generally
  requires administrative privileges.

Safety policy:

Administrative commands that modify accounts
are not executed on the host operating system.

Practical account creation and removal should
be demonstrated in an authorized virtual machine
or a dedicated laboratory environment.

The account administration section is theoretical.

Group ownership has been demonstrated practically
using chgrp on a test file.

No system accounts or groups have been modified.

TXT

        echo "[OK] Administration concepts displayed"

    fi

} | tee -a "$REPORT" ||
    fail "Administration section failed"

# -------------------------------------------------------------
# Final report verification
# -------------------------------------------------------------

echo

if [ -f "$REPORT" ] && [ -s "$REPORT" ]; then

    echo "[OK] Report generated successfully"
    echo "Report saved to: $REPORT"

else
    fail "Report is missing or empty"
fi

echo
echo "=== Script 3 finished successfully ==="

exit 0
