# Lab 01: Hands-on Linux Fundamentals

Hands-on practice on **Rocky Linux 9** covering filesystem navigation, file and directory operations, hidden files, text redirection, permissions, and local users and groups.

## Environment and Prerequisites

- Rocky Linux 9 VM
- Terminal access
- A user with `sudo` privileges for account-management tasks

> Run the commands in a dedicated lab directory. Several commands create or remove files and users.

## 1. Create Files and Directories

```bash
# Create a directory and a file inside it
mkdir -p lab1
touch lab1/file1.txt

# Create five files using brace expansion
mkdir -p lab2
touch lab2/file{1..5}.txt

# Create a nested directory structure
mkdir -p lab3/parent/child

# Create a directory and write initial content to a file
mkdir -p docs
echo "Initial documentation file" > docs/notes.txt

# Create a directory with 754 permissions
mkdir -p project
chmod 754 project

# Verify the resulting permissions
stat -c '%A (%a) %n' project
```

**Permission note:** `754` gives the owner `rwx`, the group `r-x`, and others `r--`. On a directory, read permission alone does not allow traversal; the execute bit is also required. If your intention is to let everyone list and traverse the directory while preventing non-owners from writing, use `755` instead:

```bash
chmod 755 project
stat -c '%A (%a) %n' project
```

Copy a directory recursively:

```bash
cp -r lab3 lab3_backup
```

## 2. Hidden and Non-Hidden Files

Linux treats names beginning with a dot as hidden in normal directory listings.

```bash
# Create a hidden file in your home directory
touch ~/.hidden1

# Create a directory containing visible and hidden files
mkdir -p mixed_dir
touch mixed_dir/visible.txt mixed_dir/.secret.txt

# Show all entries, including hidden ones
ls -la mixed_dir

# Find hidden regular files in this directory
find mixed_dir -maxdepth 1 -type f -name '.*' -print

# Create five hidden files
touch mixed_dir/.hidden{1..5}

# Remove only the test hidden file created in the home directory
rm -i ~/.hidden1
```

## 3. Copy and Rename Operations

```bash
# Copy a file into another directory
cp lab1/file1.txt docs/

# Rename the copied file
mv docs/file1.txt docs/renamed_file1.txt

# Copy a directory recursively
cp -r docs docs_copy

# Copy a file and give the copy a different name
cp lab2/file1.txt lab2/file1_archive.txt

# Verify the results
find docs docs_copy lab2 -maxdepth 2 -type f -print
```

## 4. Writing and Appending Text

```bash
# Create or overwrite a file
echo "Line 1: System initialization" > app.log

# Append without replacing existing content
echo "Line 2: Service check completed" >> app.log

# Edit interactively
nano app.log

# Create a multi-line file
cat <<'EOF' > multi_line.txt
Server: Rocky Linux 9
Role: DevOps Lab Environment
Status: Active
EOF

cat app.log
cat multi_line.txt
```

## 5. Users and Groups Management

These commands change system accounts. Use them only in your lab VM and check that the names do not already belong to accounts you need.

```bash
# Create a local user and group
sudo useradd -m -s /bin/bash user1
sudo groupadd group1

# Add user1 to group1 as a supplementary group
sudo usermod -aG group1 user1

# Create a user with a custom home directory
sudo useradd -m -d /opt/custom_home -s /bin/bash user2

# Create a second group and add user1 to it
sudo groupadd group2
sudo usermod -aG group2 user1

# Verify account and group membership
id user1
id user2
getent group group1
getent group group2

# List local account names
cut -d: -f1 /etc/passwd

# Remove only the lab user user2 and its home directory
sudo userdel -r user2

# Remove group2 only if it is no longer needed and has no members
sudo groupdel group2
```

## 6. Verification Checklist

- [ ] `lab1/file1.txt` exists.
- [ ] `lab2/file1.txt` through `lab2/file5.txt` exist.
- [ ] `lab3/parent/child` exists.
- [ ] `mixed_dir` contains visible and hidden files.
- [ ] `app.log` contains both lines.
- [ ] `id user1` shows supplementary membership in `group1` and `group2`.

Useful verification commands:

```bash
find lab1 lab2 lab3 docs mixed_dir -maxdepth 3 -print
stat -c '%A (%a) %U:%G %n' project
id user1
```

## 7. Cleanup

Run cleanup only inside the dedicated lab VM and only for resources created by this exercise:

```bash
rm -rf lab1 lab2 lab3 lab3_backup docs docs_copy mixed_dir project
rm -f app.log multi_line.txt
```

The lab account `user1` and its groups are intentionally not removed above. Remove them only if you are certain they were created for this exercise and are not used elsewhere.

## What I Learned

- Brace expansion can create multiple files efficiently.
- Hidden files are ordinary files whose names begin with a dot.
- Directory execute permission controls traversal.
- `>` overwrites a file; `>>` appends to it.
- Supplementary group membership can be inspected with `id`.
