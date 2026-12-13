#!/bin/bash
set -e

SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"

cd "$SCRIPT_DIR/sandbox"


mkdir -p test_ST/docs test_ST/logs test_ST/archive

touch test_ST/docs/file1.txt


if [ ! -e test_ST/docs/file2.txt ]; then
	echo "Team_OS" > test_ST/docs/file2.txt
else
	echo " file2.txt already exists "
fi


if [ -f test_ST/docs/file1.txt ]&&
 [ ! -e test_ST/logs/file1.txt ]; then

	cp test_ST/docs/file1.txt "$SCRIPT_DIR/sandbox/test_ST/logs/"
	rm test_ST/logs/file1.txt
else
	echo " Destination file already exists. skipping. "
fi


if [ ! -e test_ST/docs/renamed_file.txt ] &&
[ ! -e test_ST/archive/renamed_file.txt ]; then

	mv test_ST/docs/file2.txt test_ST/docs/renamed_file.txt
	mv -n test_ST/docs/renamed_file.txt test_ST/archive/
else
	echo " Destination already exists. skipping move. "
fi

ls -R test_ST
