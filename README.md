# Operating Systems Project — Linux & Git

## 1. Project Overview

This project demonstrates practical operating system concepts using Linux, Bash scripting, multiple programming languages, and Git version control.

The project is divided into two main subprojects:

- Linux administration and Bash scripting.
- Programming languages and Git version control.

The implementation includes functional testing, error handling, file protection mechanisms, generated reports, and screenshots documenting the development process.

## 2. Project Objectives

- Understand Linux file and directory management.
- Apply searching and text-processing commands.
- Understand Linux permissions and user information.
- Collect and analyze system information.
- Implement backup and selective file restoration.
- Develop an interactive Bash menu.
- Understand compiled and interpreted programming languages.
- Practice Git version control and repository management.
- Document implementation and testing results.

## 3. Project Structure

```text
Os-Linux-Project/
├── README.md
├── .gitignore
│
├── docs/
│   ├── screenshots/
│   └── git_demo/
│       ├── diff_demo.txt
│       ├── pull_demo.txt
│       ├── branch_demo.txt
│       └── conflict_demo.txt
│
├── subproject1_bash/
│   ├── 01_files_dirs.sh
│   ├── 02_search_text.sh
│   ├── 03_permissions_users.sh
│   ├── 04_system_info.sh
│   ├── 05_backup.sh
│   ├── 06_menu.sh
│   ├── backups/
│   │   └── .gitkeep
│   ├── reports/
│   └── sandbox/
│       └── .gitkeep
│
└── subproject2_langs/
    ├── main.py
    ├── main.c
    ├── main.cpp
    ├── Main.java
    └── main.sh
```

## 4. System Requirements

The project was developed and tested in a Linux environment.

| Tool | Purpose |
|---|---|
| Linux / Ubuntu | Operating system environment |
| Bash | Shell scripting |
| Python 3 | Python program execution |
| GCC | C compilation |
| G++ | C++ compilation |
| OpenJDK | Java compilation and execution |
| Git | Version control |
| ShellCheck | Static analysis of Bash scripts |
| GNU Coreutils | File and system operations |
| GNU Tar | Backup and restoration |

## 5. Getting Started

Clone the repository:

```bash
git clone https://github.com/moashraf7/Os-Linux-Project.git
cd Os-Linux-Project
```

No root privileges are required for the standard project demonstrations.

## 6. Subproject 1 — Linux and Bash Scripting

Navigate to the Bash subproject:

```bash
cd subproject1_bash
```

### 6.1 Files and Directories

**File:** `01_files_dirs.sh`

Demonstrates:

- Directory creation.
- File creation.
- Copying, moving, and renaming files.
- Absolute and relative paths.
- Directory structure visualization.
- Interactive deletion of designated test files.
- Handling existing files and directories.
- Symbolic link checks.

Run:

```bash
bash 01_files_dirs.sh
```

### 6.2 Searching and Text Processing

**File:** `02_search_text.sh`

Demonstrates:

- Searching for files using `find`.
- Searching file contents using `grep`.
- Recursive text searching.
- Displaying selected lines using `head` and `tail`.
- Sorting and duplicate detection using `sort` and `uniq`.
- Counting lines using `wc`.
- Combining commands using pipes.
- Saving selected results to a report.

Run with the default search pattern:

```bash
bash 02_search_text.sh
```

Run with a custom search pattern:

```bash
bash 02_search_text.sh WARNING
```

Generated report:

```text
reports/02_search_report.txt
```

### 6.3 Permissions and Users

**File:** `03_permissions_users.sh`

Demonstrates:

- Numeric and symbolic permissions.
- File and directory access permissions.
- Execution permission testing.
- Read permission testing.
- User and group information.
- Group ownership modification on test files.
- Permission verification and restoration.
- Symbolic and hard link checks.

Run:

```bash
bash 03_permissions_users.sh
```

Display additional user administration explanations:

```bash
bash 03_permissions_users.sh --explain-users
```

Administrative account creation and deletion commands are explained without modifying actual system accounts.

Generated report:

```text
reports/03_permissions_report.txt
```

### 6.4 System Information

**File:** `04_system_info.sh`

Collects and explains:

- Current user.
- Date and time.
- Hostname.
- Current working directory.
- Disk usage.
- Memory usage.
- Processes with high memory usage.
- Kernel information.
- System uptime.
- User and group identifiers.

Run:

```bash
bash 04_system_info.sh
```

The script uses a temporary report to reduce the risk of replacing a previous successful report when information collection fails.

Generated report:

```text
reports/04_system_report.txt
```

### 6.5 Backup and Restore

**File:** `05_backup.sh`

Demonstrates:

- Compressed backup creation using GNU Tar.
- Timestamped and unique archive names.
- Archive readability verification.
- SHA-256 checksum generation.
- Selective restoration of regular files.
- Unique restoration directories.
- Comparison of original and restored file contents.
- Missing source and invalid archive handling.
- Temporary file cleanup.

Create a backup using the default demonstration source:

```bash
bash 05_backup.sh
```

Run the complete backup and restoration demonstration:

```bash
bash 05_backup.sh --demo
```

Display usage instructions:

```bash
bash 05_backup.sh --help
```

Create a backup of a selected directory:

```bash
bash 05_backup.sh /path/to/source
```

Restore a selected archive member:

```bash
bash 05_backup.sh --restore \
    backups/ARCHIVE_NAME.tar.gz \
    os_lab_backup_source/data.txt
```

Replace `ARCHIVE_NAME.tar.gz` with an existing archive filename.

Generated reports:

```text
reports/05_backup_report_backup.txt
reports/05_backup_report_restore.txt
reports/05_backup_report_demo.txt
```

Backup archives are excluded from Git tracking.

### 6.6 Interactive Menu

**File:** `06_menu.sh`

Provides a unified interface for accessing the Bash subproject.

The menu demonstrates:

- Variables and user input.
- Conditional statements.
- Loops.
- Functions.
- Positional arguments.
- Input validation.
- Child script execution.
- Exit status handling.
- Signal handling.
- Operation logging.
- Confirmation of selected operations.

Run:

```bash
bash 06_menu.sh
```

Display available options:

```bash
bash 06_menu.sh --help
```

Generated report:

```text
reports/06_menu_report.txt
```

## 7. Subproject 2 — Programming Languages

The second subproject implements a simple calculator in five programming languages.

Supported operations:

- Addition.
- Subtraction.
- Multiplication.
- Division.
- Division-by-zero handling.
- Invalid operation selection handling.

Navigate to the programming subproject from the repository root:

```bash
cd subproject2_langs
```

### Python

```bash
python3 main.py
```

### C

```bash
gcc -Wall -Wextra main.c -o main_c
./main_c
```

### C++

```bash
g++ -Wall -Wextra main.cpp -o main_cpp
./main_cpp
```

### Java

```bash
javac Main.java
java Main
```

### Bash

```bash
bash main.sh
```

### Language Execution Comparison

| Language | Execution model | Tool |
|---|---|---|
| Python | Interpreted execution through a runtime | Python |
| C | Compiled to native machine code | GCC |
| C++ | Compiled to native machine code | G++ |
| Java | Compiled to bytecode and executed by the JVM | JDK |
| Bash | Interpreted shell execution | Bash |

Python implementations may also compile source code internally to bytecode. Java uses both compilation and runtime execution.

The Bash calculator uses integer arithmetic, while the other implementations support floating-point calculations.

## 8. Git and Version Control

Git was used throughout the project to track implementation changes, document testing, and manage development branches.

### Git Operations

| Operation | Purpose |
|---|---|
| `git config` | Configure repository identity |
| `git init` | Initialize a repository |
| `git status` | Inspect repository status |
| `git add` | Stage changes |
| `git commit` | Record changes |
| `git log` | Inspect commit history |
| `git diff` | Compare file changes |
| `git push` | Upload local commits |
| `git fetch` | Retrieve remote updates |
| `git pull` | Integrate remote updates |
| `git clone` | Create a repository copy |
| `git branch` | Manage branches |
| `git switch` | Switch between branches |
| `git merge` | Integrate branch changes |

### Project Branches

| Branch | Purpose |
|---|---|
| `main` | Main project implementation |
| `feature/git-demo` | Branching and merging demonstration |
| `feature/conflict-demo` | Merge conflict demonstration |

Both demonstration branches were merged into the main branch.

### Merge Conflict Resolution

A controlled merge conflict was created by modifying the same line of a demonstration file in two separate branches.

The conflict was resolved by combining both changes, staging the resolved file, and completing the merge commit.

Demonstration files are available in:

```text
docs/git_demo/
```

## 9. Testing and Validation

The project was tested using normal execution, repeated execution, and selected failure scenarios.

Testing includes:

- Bash syntax validation.
- ShellCheck static analysis.
- File and directory operations.
- Search result verification.
- Permission and ownership verification.
- System report generation.
- Backup archive verification.
- Restoration content comparison.
- Invalid argument handling.
- Symbolic and hard link rejection where implemented.
- Report protection and temporary file cleanup.
- Interactive menu operation.
- Git repository synchronization.
- Branching, merging, and conflict resolution.

Run syntax checks from the repository root:

```bash
for script in subproject1_bash/*.sh; do
    echo "Checking $script"
    bash -n "$script" || break
done
```

Run ShellCheck:

```bash
shellcheck subproject1_bash/*.sh
```

Screenshots documenting the development and testing process are available in:

```text
docs/screenshots/
```

## 10. Safety and Error Handling

The Bash scripts incorporate selected protective measures, including:

- Dedicated project workspaces.
- Quoted variables.
- Input and argument validation.
- File existence and type checks.
- Symbolic and hard link checks where appropriate.
- Confirmation before designated operations.
- Protection against unintended overwriting.
- Exit status verification.
- Temporary report and archive handling.
- Restricted permissions for selected generated files.

These measures are intended to reduce accidental data modification during educational demonstrations.

They do not constitute a complete security isolation mechanism.

## 11. Known Limitations

- The project targets Linux and GNU command-line utilities.
- The sandbox directory is a designated workspace, not an operating system security sandbox.
- Administrative account management is explained rather than performed on the host system.
- Selective restoration supports individual regular files rather than complete filesystem recovery.
- Restored files do not preserve all original metadata.
- Recorded checksums do not independently establish archive authenticity.
- The Bash calculator supports integer arithmetic.
- Input validation behavior may differ between calculator implementations.
- Generated reports depend on the execution environment.
- Git does not preserve all Linux file permission settings.
- Concurrent filesystem changes and every possible failure condition are outside the scope of this educational implementation.

## 12. Repository Management

The `.gitignore` file excludes generated files that are not required for source code submission, including:

- Compiled C and C++ executables.
- Java class files.
- Python bytecode and cache directories.
- Generated backup archives.
- Temporary sandbox contents.

Source files, selected reports, Git demonstration files, and documentation screenshots are tracked.

## 13. Documentation

| Location | Description |
|---|---|
| `README.md` | Project overview and execution guide |
| `docs/screenshots/` | Development and testing evidence |
| `docs/git_demo/` | Git demonstration files |
| `subproject1_bash/reports/` | Generated execution reports |
| `subproject1_bash/` | Bash source scripts |
| `subproject2_langs/` | Calculator source programs |

Additional final submission documentation will include a project report, a screenshot index, and an AI usage declaration.

## 14. AI Usage

AI was used as a technical assistant throughout the project development process. Its assistance included explaining technical concepts, suggesting code improvements, providing code examples and revisions, identifying errors, comparing implementation approaches, and supporting testing and documentation.

The student actively participated in reviewing implementation decisions, modifying scripts, executing commands, performing practical tests, documenting actual results, and managing the Git repository.

A separate AI usage declaration describes the assistance received and the contributor’s responsibilities.

## 15. Conclusion

This project provides practical experience with Linux command-line operations, Bash scripting, programming language execution models, and Git version control.

The implementation emphasizes functional testing, error handling, organized documentation, and understanding the behavior of operating system tools.

## 16. Final Project Documents

- [Final Project Report (PDF)](docs/Final_Project_Report.pdf)
- [Screenshot Index](docs/SCREENSHOT_INDEX.md)
