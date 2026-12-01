# Lab 04: Finalizing Linux Administration & Bash Automation

A Linux administration capstone based on the Senior Academy DevOps Engineer Diploma task sheet. The scenario covers team access control, SSH hardening, firewall configuration, disk monitoring, scheduled automation, and permission validation.

> **Environment note:** Commands in this guide use Ubuntu/Debian conventions (`apt` and the `ssh` service). Package and service names may differ on RHEL/Rocky Linux. Run this lab on a disposable VM or ensure you have console access before changing SSH or firewall settings.

## Lab Objectives

- Create users and groups and apply directory permissions.
- Change the SSH listening port from 22 to 2223.
- Install and manage Nginx and firewalld.
- Allow SSH and HTTP traffic through the firewall.
- Create a Bash disk-usage monitoring script.
- Schedule recurring and one-time tasks with `cron` and `at`.
- Validate access boundaries using different user accounts.

## Part 1: User, Group, and Permission Management

### Task 1.1: User and Group Provisioning

Create the required groups and users. The checks below make group and user creation safe to repeat if an item already exists.

```bash
# Create groups if they do not already exist
getent group sec-audit >/dev/null || sudo groupadd sec-audit
getent group analytics >/dev/null || sudo groupadd analytics

# Create users with /bin/bash as their login shell
id audit-lead >/dev/null 2>&1 || sudo useradd -m -s /bin/bash -g sec-audit audit-lead
id data-analyst >/dev/null 2>&1 || sudo useradd -m -s /bin/bash -g analytics data-analyst

# Set initial passwords (you will be prompted)
sudo passwd audit-lead
sudo passwd data-analyst
```

Verify the accounts and their primary groups:

```bash
id audit-lead
id data-analyst
getent group sec-audit
getent group analytics
```

### Task 1.2: Directory Ownership and Access Control

The directory must be owned by `audit-lead`, have `analytics` as its group, and use mode `770`. This gives the owner and group read, write, and execute permissions while denying access to others.

```bash
sudo mkdir -p /srv/analytics_data
sudo chown audit-lead:analytics /srv/analytics_data
sudo chmod 770 /srv/analytics_data

# Verify owner, group, and numeric permissions
stat -c '%A (%a) %U:%G %n' /srv/analytics_data
```

Expected permission format:

```text
drwxrwx--- (770) audit-lead:analytics /srv/analytics_data
```

![Directory ownership and permissions](https://github.com/user-attachments/assets/a60c5d2c-ecc6-4be5-a9df-11e3c0aea1af)

## Part 2: SSH Hardening, Service Control, and Firewalld

### Task 2.1 and 2.2: Install Services and Prepare SSH

Install the required packages and enable the web and SSH services:

```bash
sudo apt update
sudo apt install -y nginx firewalld openssh-server

sudo systemctl enable --now nginx
sudo systemctl enable --now ssh
```

Before enabling or changing firewall rules on a remote server, confirm which zone is active and make sure your current SSH access is allowed. On a remote machine, keep the current SSH session open and retain console access if possible. If UFW is already active on Ubuntu, review the safe UFW-to-firewalld transition in [Case Study 02](../Case-Study-02-Firewalld-Management/README.md) before enabling firewalld; do not run two firewall managers without a deliberate migration plan.

```bash
sudo systemctl enable --now firewalld
sudo firewall-cmd --get-active-zones
```

### Task 2.3: Add Firewall Rules Before Changing the SSH Port

Identify the zone attached to the server's network interface from `--get-active-zones`. Replace `public` below with the actual active zone if it is different.

```bash
ZONE=public

# Keep the current SSH service (normally port 22) available during migration
sudo firewall-cmd --permanent --zone="$ZONE" --add-service=ssh

# Allow the new SSH port and HTTP traffic
sudo firewall-cmd --permanent --zone="$ZONE" --add-port=2223/tcp
sudo firewall-cmd --permanent --zone="$ZONE" --add-service=http

# Apply and verify the permanent rules
sudo firewall-cmd --reload
sudo firewall-cmd --zone="$ZONE" --list-all
```

### Change the SSH Listening Port

Back up the configuration before editing it:

```bash
sudo cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
sudoedit /etc/ssh/sshd_config
```

Set the SSH port directive to:

```text
Port 2223
```

Make sure the effective SSH configuration does not retain an unintended port 22 directive in another included configuration file.

Validate the configuration before restarting the service:

```bash
sudo /usr/sbin/sshd -t
sudo systemctl restart ssh

# Confirm that the SSH daemon is listening on port 2223
sudo ss -lntp | grep ':2223'
```

**If systemd socket activation is enabled:** Check whether `ssh.socket` is active:

```bash
systemctl is-active ssh.socket
```

If it is active, the socket unit may control the listening port independently of `sshd_config`. Create a systemd override so the socket listens on 2223:

```bash
sudo mkdir -p /etc/systemd/system/ssh.socket.d
sudo tee /etc/systemd/system/ssh.socket.d/override.conf >/dev/null <<'EOF'
[Socket]
ListenStream=
ListenStream=2223
EOF

sudo systemctl daemon-reload
sudo systemctl restart ssh.socket
sudo ss -lntp | grep ':2223'
```

Only use this socket override when `ssh.socket` is active. Keep the original SSH session open during the change.

**Connection safety check:** Open a second terminal and test a new connection using port 2223 (use the server's IP address when connecting remotely):

```bash
ssh -p 2223 audit-lead@localhost
```

Do not close the original SSH session until the new connection succeeds. After confirming the new port works, you may remove the old port 22 firewall allowance if it is no longer required:

```bash
sudo firewall-cmd --permanent --zone="$ZONE" --remove-service=ssh
sudo firewall-cmd --reload
```

If the SSH configuration is invalid, restore the backup from the existing administrative session or VM console:

```bash
sudo cp -a /etc/ssh/sshd_config.bak /etc/ssh/sshd_config
sudo /usr/sbin/sshd -t
sudo systemctl restart ssh
```

![Firewall configuration](https://github.com/user-attachments/assets/7182dd2f-2367-4a8c-96e5-26dc7d426205)

> **Lesson learned:** Allow the new SSH port in the firewall before changing the daemon configuration. Keep the existing session open, validate with `sshd -t`, and prove that a second connection works before closing the original session.

## Part 3: Intermediate Bash Automation Scripting

### Task 3.1: Disk Health Script Construction

The task requires an executable script at `/usr/local/bin/disk_checker.sh`, a log file at `/var/log/disk_health.log`, a date/time variable, a monitoring function, and output/error redirection. The reusable script source is included in this repository:

[**scripts/disk_checker.sh**](./scripts/disk_checker.sh)

The script checks the root filesystem (`/`) against an 80% used-space threshold. It prints **High Disk Usage Warning** when usage exceeds the threshold and **Disk Usage Normal** otherwise. It also validates the value returned by `df` and sends errors to standard error.

Install the script at the required system path and make it executable:

```bash
sudo install -m 0755 scripts/disk_checker.sh /usr/local/bin/disk_checker.sh

# Run the script and inspect its log
sudo /usr/local/bin/disk_checker.sh
sudo tail -n 10 /var/log/disk_health.log
```

The script appends both standard output and standard error to the log using:

```bash
check_disk_space >> "$LOG_FILE" 2>> "$LOG_FILE"
```

> **Screenshot refresh:** The previous disk-monitoring image came from an earlier script revision, so it has been removed from the current walkthrough rather than presented as fresh execution evidence. Capture the current command output and log using the steps in [Screenshot Refresh Guide](../../SCREENSHOT-REFRESH.md).

## Part 4: Task Scheduling (`cron` and `at`)

### Task 4.1: Recurring Task Automation with Cron

Create a system cron file in `/etc/cron.d`. System cron files include the account that should run the command; here the job runs as root because the script writes to `/var/log`.

```bash
sudo apt install -y cron
sudo systemctl enable --now cron

echo '0 23 * * * root /usr/local/bin/disk_checker.sh' | sudo tee /etc/cron.d/disk-checker >/dev/null
sudo chmod 644 /etc/cron.d/disk-checker

# Verify the installed schedule
sudo cat /etc/cron.d/disk-checker
sudo systemctl status cron --no-pager
```

The schedule `0 23 * * *` runs every day at 11:00 PM (server local time).

### Task 4.2: One-Time Task Scheduling with At

Schedule a compressed backup of `/var/log` for 15 minutes from now:

```bash
sudo apt install -y at
sudo systemctl enable --now atd

echo 'tar -czf /tmp/logs_backup.tar.gz /var/log' | sudo at now + 15 minutes

# Check the pending job
sudo atq
```

After the scheduled time, verify that the archive exists and can be listed:

```bash
sudo ls -lh /tmp/logs_backup.tar.gz
sudo tar -tzf /tmp/logs_backup.tar.gz | head
```

![Scheduled task output](https://github.com/user-attachments/assets/4be8b64e-119f-4a28-838d-9d3bf39e8ed7)

## Part 5: Permission Validation and Verification Checklist

Run each test under the account named in the first column. The expected results below follow from the requested group membership and directory mode `770`.

Before Test Case 5, make sure the `other` account exists and is not a member of `analytics` or `sec-audit`:

```bash
id other >/dev/null 2>&1 || sudo useradd -m -s /bin/bash other
id other
```

| Test Case / User | Command | Expected Behavior | Actual Behavior |
|---|---|---|---|
| **1 — data-analyst** | `touch /srv/analytics_data/report.csv` | **Success.** The user belongs to the `analytics` group, which has `rwx` permission on the directory. The file should be created. | The file `/srv/analytics_data/report.csv` was created without errors. |
| **2 — data-analyst** | `systemctl restart nginx` | **Denied without administrative authorization.** A standard user should not be able to restart a system service without an authorized privilege mechanism. | The unprivileged service restart did not complete; the recorded response was `Interactive authentication required`. |
| **3 — audit-lead** | `ssh -p 2223 audit-lead@localhost` | **Success.** The SSH daemon should accept a connection on port `2223` and authenticate the account. | The account authenticated and opened an interactive shell on port `2223`. |
| **4 — audit-lead** | `sudo /usr/local/bin/disk_checker.sh` | **Denied if the account is not in sudoers.** The command should not run with elevated privileges unless the account is explicitly authorized. | The command was rejected with `audit-lead is not in the sudoers file`. |
| **5 — other** | `cat /srv/analytics_data/report.csv` | **Denied.** Mode `770` removes all permissions for others, including directory traversal. | The command returned `Permission denied`. |

> **Recording note:** The Actual Behavior column preserves the results already recorded in this repository. Re-run the five tests and update these cells if your own observed output differs. The assignment sheet asks for actual observations; do not report an expected result as an actual result without executing the command.

> **Firewall verification note:** Connecting to `localhost` verifies the SSH listener and account authentication, but it does not prove that the firewall permits inbound traffic through the network interface. From a second VM or another host, test `ssh -p 2223 audit-lead@SERVER_IP` to verify the network path and firewall rule as well.

To run the tests interactively, switch to the relevant account and then execute the command without adding `sudo` unless the test itself includes it:

```bash
sudo -iu data-analyst
touch /srv/analytics_data/report.csv
systemctl restart nginx
exit

sudo -iu audit-lead
ssh -p 2223 audit-lead@localhost
sudo /usr/local/bin/disk_checker.sh
exit

sudo -iu other
cat /srv/analytics_data/report.csv
exit
```

![Permission validation results](https://github.com/user-attachments/assets/ea2c4a2b-da24-4ca3-850b-94bece2f2244)

## Troubleshooting Notes

- **SSH connection refused on port 2223:** Check `sudo sshd -t`, `sudo systemctl status ssh`, and `sudo ss -lntp | grep ':2223'`. Confirm that the active firewall zone allows `2223/tcp`.
- **Firewall rule appears missing:** Verify that the rule was added to the zone attached to the network interface, then inspect it with `sudo firewall-cmd --zone="$ZONE" --list-all`.
- **Disk log is not updated:** Run the script with `sudo` and check that `/var/log` is writable by root.
- **Cron job does not run:** Check the cron service, the file permissions of `/etc/cron.d/disk-checker`, and the server's local time.
- **At job is not queued:** Confirm that the `at` package is installed and the `atd` service is active.

## What I Learned

- Group ownership and directory execute permission control access to shared directories.
- SSH changes must be staged so that remote access is not lost.
- Firewall rules must match the active network zone and the daemon's listening port.
- Bash scripts should validate command output and log both normal results and errors.
- Cron and at solve different scheduling needs: recurring versus one-time execution.
- Permission tests should be executed as the intended users, not as root.

## Cleanup (Optional — Disposable Lab Only)

Remove the cron job and temporary test artifacts when you no longer need them:

```bash
sudo rm -f /etc/cron.d/disk-checker
sudo rm -f /tmp/logs_backup.tar.gz
sudo rm -f /srv/analytics_data/report.csv
```

Do not remove the users, groups, firewall rules, or SSH configuration if you still need this VM for other labs.
