
#!/bin/bash

# =============================================================
# Script 1: Files and Directories (Task 4.1)
#
# Features:
# - Directory and file creation
# - Absolute and relative paths
# - Copy, rename and move operations
# - Interactive file deletion
# - Error handling (Fail Fast)
# - Symbolic link protection
# - Tree display with ls fallback
# =============================================================

# ---------- Configuration ----------

SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
MAIN_DIR="$SCRIPT_DIR/sandbox/os_lab_files"

echo "=== Script 1: Files and Directories ==="
echo "Main directory: $MAIN_DIR"

# =============================================================
# Helper Functions
# =============================================================

# Check whether a path is available

path_free() {
    [ ! -e "$1" ] && [ ! -L "$1" ]
}

# Create a directory safely

make_dir() {
    if [ -L "$1" ]; then
        echo "[FAIL] Symbolic link is not allowed: $1" >&2
        exit 1

    elif [ -d "$1" ]; then
        echo "[SKIP] Directory already exists: $1"

    elif mkdir -p -- "$1"; then
        echo "[OK] Directory created: $1"

    else
        echo "[FAIL] Could not create directory: $1" >&2
        exit 1
    fi
}

# Create a file safely

make_file() {
    if [ -L "$1" ]; then
        echo "[FAIL] Symbolic link is not allowed: $1" >&2
        exit 1

    elif [ -f "$1" ]; then
        echo "[SKIP] File already exists: $1"

    elif [ -e "$1" ]; then
        echo "[FAIL] Path is not a regular file: $1" >&2
        exit 1

    elif touch -- "$1"; then
        echo "[OK] File created: $1"

    else
        echo "[FAIL] Could not create file: $1" >&2
        exit 1
    fi
}

# Display directory structure

show_structure() {
    if command -v tree >/dev/null 2>&1; then
        tree "$MAIN_DIR" || ls -R "$MAIN_DIR" || exit 1
    else
        ls -R "$MAIN_DIR" || exit 1
    fi
}

# =============================================================
# 1. Create Directories
# =============================================================

echo
echo "--- Create Directories ---"

make_dir "$SCRIPT_DIR/sandbox"
make_dir "$MAIN_DIR"

cd "$MAIN_DIR" || exit 1

echo "Current directory: $(pwd)"

for d in docs images copies; do
    make_dir "$d"
done

# =============================================================
# 2. Create Sample Files
# =============================================================

echo
echo "--- Create Sample Files ---"

make_file docs/notes.txt
make_file docs/temp1.txt
make_file docs/temp2.txt
make_file images/pic1.txt

# Create report only if neither name exists

if path_free docs/report.txt &&
   path_free docs/report_final.txt; then

    make_file docs/report.txt
fi

# Create draft only if it has not already been moved

if path_free docs/draft.txt &&
   path_free images/draft.txt; then

    make_file docs/draft.txt
fi

# Write content only if notes.txt is empty

if [ ! -s docs/notes.txt ]; then

    if ! echo "Hello OS Lab" > docs/notes.txt; then
        echo "[FAIL] Could not write to notes.txt" >&2
        exit 1
    fi

fi

# =============================================================
# 3. Absolute vs Relative Paths
# =============================================================

echo
echo "--- Absolute vs Relative Paths ---"

echo "Current directory: $(pwd)"

# Absolute path

echo "Absolute path: $MAIN_DIR/docs"
ls "$MAIN_DIR/docs" || exit 1

# Relative path

echo
echo "Relative path: docs"
ls docs || exit 1

# Convert a relative path into an absolute path

echo
echo "Full path of relative file:"
realpath docs/notes.txt || exit 1

# =============================================================
# 4. Copy
# =============================================================

echo
echo "--- Copy ---"

if ! path_free copies/notes_copy.txt; then

    echo "[SKIP] Destination already exists"

elif cp -- docs/notes.txt copies/notes_copy.txt; then

    echo "[OK] Copied docs/notes.txt -> copies/notes_copy.txt"

else

    echo "[FAIL] Copy failed" >&2
    exit 1

fi

# =============================================================
# 5. Rename
# =============================================================

echo
echo "--- Rename ---"

if [ -f docs/report.txt ] &&
   [ ! -L docs/report.txt ] &&
   path_free docs/report_final.txt; then

    if mv -- docs/report.txt docs/report_final.txt; then

        echo "[OK] Renamed report.txt -> report_final.txt"

    else

        echo "[FAIL] Rename failed" >&2
        exit 1

    fi

else

    echo "[SKIP] Nothing to rename or destination exists"

fi

# =============================================================
# 6. Move
# =============================================================

echo
echo "--- Move ---"

if [ -f docs/draft.txt ] &&
   [ ! -L docs/draft.txt ] &&
   path_free images/draft.txt; then

    if mv -- docs/draft.txt images/draft.txt; then

        echo "[OK] Moved docs/draft.txt -> images/draft.txt"

    else

        echo "[FAIL] Move failed" >&2
        exit 1

    fi

else

    echo "[SKIP] Nothing to move or destination exists"

fi

# =============================================================
# 7. Display Directory Structure
# =============================================================

echo
echo "--- Directory Structure Before Deletion ---"

show_structure

# =============================================================
# 8. Delete Temporary Files
# =============================================================

echo
echo "--- Delete Temporary Files ---"

for f in docs/temp1.txt docs/temp2.txt; do

    if [ -L "$f" ]; then

        echo "[FAIL] Refusing to delete symbolic link: $f" >&2
        exit 1

    elif [ -f "$f" ]; then

        if rm -i -- "$f"; then

            if [ -e "$f" ]; then

                echo "[SKIP] File kept: $f"

            else

                echo "[OK] File deleted: $f"

            fi

        else

            echo "[FAIL] Could not delete: $f" >&2
            exit 1

        fi

    elif [ -e "$f" ]; then

        echo "[FAIL] Not a regular file: $f" >&2
        exit 1

    else

        echo "[SKIP] File does not exist: $f"

    fi

done

# =============================================================
# 9. Final Directory Structure
# =============================================================

echo
echo "--- Final Directory Structure ---"

show_structure

echo
echo "=== Script 1 finished successfully ==="

exit 0
