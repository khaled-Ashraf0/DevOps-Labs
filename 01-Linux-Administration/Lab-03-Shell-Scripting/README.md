# Lab 03: Bash Scripting Fundamentals

A set of practical Bash exercises covering interactive input, validation, conditional logic, loops, functions, package installation checks, and system information.

## Environment and Prerequisites

- Bash on Linux
- Ubuntu/Debian for the APT package-management exercise
- `sudo` access for installing packages

The executable scripts are stored in this directory so they can be reviewed and run directly. All lab images are grouped in the dedicated `screenshots/` folder.

## Problem 1: User Input and Formatting — [`greeting.sh`](./greeting.sh)

Prompts for a name and city, then displays a formatted greeting.

```bash
chmod +x greeting.sh
./greeting.sh
```

![Greeting script output](./screenshots/greeting-output.png)

## Problem 2: Conditional Statements — [`vote_check.sh`](./vote_check.sh)

Reads an age, validates that it is a non-negative integer, and checks whether it is at least 18.

```bash
chmod +x vote_check.sh
./vote_check.sh
```

![Vote check output](./screenshots/vote.png)

## Problem 3: Loops and File Management — [`mybackup`](./mybackup)

Copies every `.txt` file in the current directory to a corresponding `.txt.bak` file. The script safely handles the case where no matching text files exist.

```bash
chmod +x mybackup
./mybackup
```

Run it from a disposable test directory containing text files so the created backup copies are easy to inspect.

![Backup loop output](./screenshots/backup-output.png)

## Problem 4: Functions and Arithmetic — [`multiply.sh`](./multiply.sh)

Reads two integers and passes them to a Bash function that prints their product.

```bash
chmod +x multiply.sh
./multiply.sh
```

![Multiply function output](./screenshots/multiply.png)

## Problem 5: Package Management — [`install_pkg.sh`](./install_pkg.sh)

Installs the `tree` package using APT and reports its installed package version. This exercise is intended for Ubuntu/Debian.

```bash
chmod +x install_pkg.sh
./install_pkg.sh
```

The script uses `sudo` for package operations. Review the script before running it because it updates the local package index and installs software.

![Package installation output](./screenshots/install_pkg.png)

## Problem 6: System Monitoring — [`sysinfo.sh`](./sysinfo.sh)

Displays the current user, hostname, available space on the root filesystem, and system uptime.

```bash
chmod +x sysinfo.sh
./sysinfo.sh
```

![System information output](./screenshots/sysinfo.png)

## Verification and Troubleshooting

The screenshots are retained as evidence from the original lab run. After running the refined scripts, refresh any screenshot whose displayed output differs from the current script behavior.

Check Bash syntax before execution:

```bash
bash -n greeting.sh vote_check.sh mybackup multiply.sh install_pkg.sh sysinfo.sh
```

Useful checks:

```bash
file greeting.sh vote_check.sh mybackup multiply.sh install_pkg.sh sysinfo.sh
ls -l
```

- **Permission denied:** Make the relevant file executable with `chmod +x filename`.
- **APT command not found:** Run the package exercise on Ubuntu/Debian; Rocky Linux uses DNF instead.
- **No backup files created:** Run `mybackup` in a directory containing one or more `.txt` files.
- **Invalid numeric input:** The age and multiplication scripts reject non-integer input and ask for valid values.

## What I Learned

- How to read input and format output in Bash.
- How to validate values before using numeric comparisons.
- How loops can automate repetitive file operations.
- How functions organize reusable logic.
- How to check the exit status of system commands.
- How to combine Linux utilities to produce a small system report.
