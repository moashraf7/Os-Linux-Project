#!/bin/bash

mkdir -p test_ST/docs test_ST/logs test_ST/archive

#	Relative Path
touch test_ST/docs/file1.txt
echo "Team_OS" > test_ST/docs/file2.txt

#	Absolute Path
cp test_ST/docs/file1.txt "$HOME/Os-Linux-Project/subproject1_bash/test_ST/logs/"

#	Rename
mv test_ST/docs/file2.txt test_ST/docs/renamed_file.txt

#	Move
mv test_ST/docs/renamed_file.txt test_ST/archive/

#	Remove 
rm -f test_ST/logs/file1.txt

ls -R test_ST
