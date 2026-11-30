# Case Study 02: Firewall Zones, Runtime Rules, and Persistent Policy with firewalld

This case study practices firewall inspection, runtime and permanent rules, service and port control, and a simple web-tier access policy using `firewalld`.

## Scope and Safety

- Examples are suitable for a lab VM running Rocky Linux 9 or Ubuntu with `firewalld` installed.
- Package-management commands differ by distribution.
- **Do not enable, disable, or replace firewall managers on a remote server unless you have console/out-of-band access and have confirmed the current SSH path will remain allowed.**
- The example zone below is `public`. Replace it with the zone actually bound to your network interface.

## 1. Install and Start firewalld

### Rocky Linux 9

```bash
sudo dnf install -y firewalld
sudo systemctl enable --now firewalld
```

### Ubuntu Server

First inspect the current firewall state:

```bash
sudo ufw status verbose
```

If UFW is installed and active, inspect its current policy first:

```bash
sudo ufw status verbose
```

If you are intentionally switching from UFW to firewalld, do so only in a disposable VM or with console access. Before disabling UFW on a remote host, explicitly allow the SSH port currently used for administration. For example, if the current connection uses port 22:

```bash
sudo ufw allow OpenSSH
```

If your current SSH connection uses a custom port, allow that exact TCP port instead. After confirming the access rule and arranging console recovery, disable UFW:

```bash
sudo ufw disable
sudo systemctl disable --now ufw
```

Then install and start firewalld:

```bash
sudo apt update
sudo apt install -y firewalld
sudo systemctl enable --now firewalld
```

Verify the service:

```bash
sudo systemctl is-active firewalld
sudo firewall-cmd --state
```

## 2. Inspect Zones and Interfaces

```bash
# List available zones
sudo firewall-cmd --get-zones

# Identify zones bound to active interfaces
sudo firewall-cmd --get-active-zones

# Show the default zone
sudo firewall-cmd --get-default-zone
```

Choose the zone that is actually attached to the interface carrying your traffic. For the examples below, assume it is `public`:

```bash
ZONE=public
sudo firewall-cmd --zone="$ZONE" --list-all
```

Do not assume the interface is named `ens33`; interface names vary between virtual machines and cloud environments.

## 3. Runtime Service Rule

Runtime rules take effect immediately but are not retained after a firewalld reload or restart unless they are also made permanent.

```bash
ZONE=public

# Temporarily allow HTTP
sudo firewall-cmd --zone="$ZONE" --add-service=http

# Verify the runtime service list
sudo firewall-cmd --zone="$ZONE" --list-services
```

## 4. Runtime Port Rule

Temporarily allow inbound TCP port 8080:

```bash
ZONE=public
sudo firewall-cmd --zone="$ZONE" --add-port=8080/tcp
sudo firewall-cmd --zone="$ZONE" --list-ports
```

## 5. Revoke a Runtime Rule

Remove the HTTP runtime allowance and confirm the change:

```bash
ZONE=public
sudo firewall-cmd --zone="$ZONE" --remove-service=http
sudo firewall-cmd --zone="$ZONE" --list-services
```

## 6. Add Permanent Rules

Permanent rules are written to disk. Reload firewalld to apply them to the runtime configuration:

```bash
ZONE=public

sudo firewall-cmd --permanent --zone="$ZONE" --add-service=https
sudo firewall-cmd --reload

# Verify the resulting runtime configuration
sudo firewall-cmd --zone="$ZONE" --list-all
```

To compare the stored permanent configuration with the live configuration:

```bash
sudo firewall-cmd --permanent --zone="$ZONE" --list-all
sudo firewall-cmd --zone="$ZONE" --list-all
```

## 7. Rocky Linux 9 Web-Tier Practice

Apply a persistent lab policy that permits SSH, HTTP, HTTPS, and TCP port 8080:

```bash
ZONE=public

sudo firewall-cmd --permanent --zone="$ZONE" --add-service=ssh
sudo firewall-cmd --permanent --zone="$ZONE" --add-service=http
sudo firewall-cmd --permanent --zone="$ZONE" --add-service=https
sudo firewall-cmd --permanent --zone="$ZONE" --add-port=8080/tcp

sudo firewall-cmd --reload
sudo firewall-cmd --zone="$ZONE" --list-all
```

## 8. Ubuntu Server Practice

If UFW is active, decide which firewall manager will own the host policy before proceeding. On a remote machine, preserve the active SSH rule and have console recovery available.

After firewalld is running, identify the active zone and test a runtime rule:

```bash
sudo firewall-cmd --get-active-zones

ZONE=public
sudo firewall-cmd --zone="$ZONE" --add-service=http
sudo firewall-cmd --zone="$ZONE" --list-services
sudo firewall-cmd --zone="$ZONE" --remove-service=http
```

## 9. Final Lab Policy and Verification

**Lab target policy (not a production security certification):**

- Allowed services: `ssh`, `http`, `https`
- Allowed port: `8080/tcp`

```bash
ZONE=public

sudo firewall-cmd --permanent --zone="$ZONE" --add-service=ssh
sudo firewall-cmd --permanent --zone="$ZONE" --add-service=http
sudo firewall-cmd --permanent --zone="$ZONE" --add-service=https
sudo firewall-cmd --permanent --zone="$ZONE" --add-port=8080/tcp

sudo firewall-cmd --reload
sudo firewall-cmd --zone="$ZONE" --list-all
```

The expected service and port entries are:

```text
services: ssh http https
ports: 8080/tcp
```

The interface and zone labels in your output depend on your own machine; do not expect a literal interface name such as `ens33`.

![Firewall lab result](https://github.com/user-attachments/assets/1c3519c9-b829-4c84-8e20-921ffb91179a)

## 10. Rollback and Troubleshooting

To remove only the sample permanent rules created by this lab:

```bash
ZONE=public

sudo firewall-cmd --permanent --zone="$ZONE" --remove-service=http
sudo firewall-cmd --permanent --zone="$ZONE" --remove-service=https
sudo firewall-cmd --permanent --zone="$ZONE" --remove-port=8080/tcp
# Remove SSH only if you are certain another rule preserves your required access.
sudo firewall-cmd --reload
```

- **Rule does not appear:** Check the zone and interface with `firewall-cmd --get-active-zones`.
- **Runtime rule disappears:** This is expected after reload if it was not added permanently.
- **SSH access is lost:** Use VM/cloud console access to inspect sshd and firewall state; do not rely on a second SSH connection that cannot be established.
- **UFW and firewalld are both active:** Choose one firewall manager for the lab and document the transition.

## What I Learned

- A zone represents a trust level and is associated with interfaces or sources.
- Runtime changes are temporary; permanent changes survive reloads.
- Rules must be applied to the zone carrying the traffic.
- Firewall changes can interrupt remote administration, so preserve a recovery path.
