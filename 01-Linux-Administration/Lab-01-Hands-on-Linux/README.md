# Lab 01: Hands-on Linux Fundamentals

Hands-on practice on **Rocky Linux 9** covering filesystem navigation, file and directory operations, hidden files, text redirection, permissions, and local users and groups.

## Environment and Prerequisites

- Rocky Linux 9 VM
- Terminal access
- A user with `sudo` privileges for account-management tasks

> Run the commands in a dedicated lab directory. Several commands create or remove files and users.

## 1. Create Files and Directories

```bash
mkdir -p lab1
touch lab1/file1.txt

mkdir -p lab2
touch lab2/file{1..5}.txt

mkdir -p lab3/parent/child

mkdir -p docs
echo "Initial documentation file" > docs/notes.txt

mkdir -p project
chmod 754 project
stat -c '%A (%a) %n' project
```

**Permission note:** `754` gives the owner `rwx`, the group `r-x`, and others `r--`. On a directory, read permission alone does not allow traversal; execute permission is also required. If the intention is to let everyone list and traverse the directory while preventing non-owners from writing, use `755` instead:

```bash
chmod 755 project
stat -c '%A (%a) %n' project
```

Copy a directory recursively:

```bash
cp -r lab3 lab3_backup
```

## 2. Hidden and Non-Hidden Files

```bash
touch ~/.hidden1
mkdir -p mixed_dir
touch mixed_dir/visible.txt mixed_dir/.secret.txt

ls -la mixed_dir
find mixed_dir -maxdepth 1 -type f -name '.*' -print

touch mixed_dir/.hidden{1..5}
rm -i ~/.hidden1
```

## 3. Copy and Rename Operations

```bash
cp lab1/file1.txt docs/
mv docs/file1.txt docs/renamed_file1.txt
cp -r docs docs_copy
cp lab2/file1.txt lab2/file1_archive.txt

find docs docs_copy lab2 -maxdepth 2 -type f -print
```

## 4. Writing and Appending Text

```bash
echo "Line 1: System initialization" > app.log
echo "Line 2: Service check completed" >> app.log
nano app.log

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
sudo useradd -m -s /bin/bash user1
sudo groupadd group1
sudo usermod -aG group1 user1

sudo useradd -m -d /opt/custom_home -s /bin/bash user2

sudo groupadd group2
sudo usermod -aG group2 user1

id user1
id user2
getent group group1
getent group group2
cut -d: -f1 /etc/passwd

sudo userdel -r user2

# Remove user1 from group2 before deleting the group
sudo gpasswd -d user1 group2
sudo groupdel group2
```

## 6. Verification Checklist

- [ ] `lab1/file1.txt` exists.
- [ ] `lab2/file1.txt` through `lab2/file5.txt` exist.
- [ ] `lab3/parent/child` exists.
- [ ] `mixed_dir` contains visible and hidden files.
- [ ] `app.log` contains both lines.
- [ ] `id user1` shows membership in `group1` and `group2` before cleanup.

Useful commands:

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

The lab account `user1` and group `group1` are intentionally not removed above. Remove them only if you are certain they were created for this exercise and are not used elsewhere.

## What I Learned

- How brace expansion creates multiple files efficiently.
- How hidden files work in Linux.
- Why directory execute permission controls traversal.
- How `>` overwrites a file while `>>` appends to it.
- How supplementary group membership is inspected and managed.
