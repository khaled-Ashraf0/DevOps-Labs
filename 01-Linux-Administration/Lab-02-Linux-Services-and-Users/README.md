# Lab 02: Linux Package, Service, and User Management

Hands-on administration tasks on **Ubuntu Server** covering APT package removal, `systemd` service auditing, OpenSSH server deployment, and password status inspection.

## Environment and Prerequisites

- Ubuntu Server
- A user with `sudo` privileges
- Network access to the configured APT repositories

> Package removal and account changes affect the VM. Use a dedicated lab environment.

## 1. Package Removal and Dependency Cleanup

Check whether Nginx is installed before removing it:

```bash
dpkg -l nginx
```

Purge Nginx and then remove dependencies that are no longer needed:

```bash
sudo apt purge -y nginx
sudo apt autoremove -y
```

Verify that the package is no longer installed:

```bash
dpkg -s nginx
```

A non-zero exit status from `dpkg -s` indicates that the package is not installed.

## 2. Auditing systemd Services

Export active services to a text file in the current directory:

```bash
systemctl list-units --type=service --state=active --no-pager > active.txt

# Display the first ten lines
head -n 10 active.txt
```

Export failed services and inspect the result:

```bash
systemctl list-units --type=service --state=failed --no-pager > failed.txt
cat failed.txt
```

An empty failed-service list is a valid result; it means systemd did not report failed service units at the time of the check.

## 3. Installing and Enabling OpenSSH Server

```bash
sudo apt update
sudo apt install -y openssh-server

# Enable SSH at boot and start it now
sudo systemctl enable --now ssh

# Verify the service and listening socket
sudo systemctl status ssh --no-pager
sudo ss -lntp | grep ':22'
```

The default SSH port is normally 22 unless the server configuration has been changed.

## 4. User Account Password and Status Management

The exercise uses an account named `devops_user`. Check whether it exists first:

```bash
getent passwd devops_user
```

If it does not exist and this is your lab VM, create it:

```bash
sudo useradd -m -s /bin/bash devops_user
```

Inspect its password status:

```bash
sudo passwd -S devops_user
```

Common status markers include:

- `P`: a password is set.
- `L`: the password is locked.
- `NP`: no password is set.

Set or change the password interactively:

```bash
sudo passwd devops_user
```

Check the status again:

```bash
sudo passwd -S devops_user
```

> **Password policy note:** The minimum password length and complexity are controlled by the system's configured password-quality policy. Do not assume that every Ubuntu installation enforces an eight-character minimum by default.

## 5. Verification Checklist

- [ ] Nginx package state has been checked after removal.
- [ ] `active.txt` contains the active service listing.
- [ ] `failed.txt` contains the failed service listing (possibly empty).
- [ ] OpenSSH is enabled and active.
- [ ] The `devops_user` account exists.
- [ ] Password status was checked before and after setting a password.

## 6. Cleanup

Remove the text files created by this lab:

```bash
rm -f active.txt failed.txt
```

Do not remove OpenSSH or the `devops_user` account if another lab depends on them.

## What I Learned

- APT can purge packages and remove unused dependencies.
- systemd can report active and failed units.
- OpenSSH must be enabled and running before remote login is available.
- `passwd -S` reports account password status; it does not reveal the password.
