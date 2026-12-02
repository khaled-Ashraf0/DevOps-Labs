# DevOps Labs

A hands-on portfolio documenting my practical learning journey in **Linux Administration, Bash Scripting, Docker, and DevOps fundamentals**. This repository contains labs and case studies, with commands, configuration examples, and screenshots where applicable.

The repository is actively updated as I complete and publish new exercises.

## Repository Structure

~~~text
DevOps-Labs/
├── .gitignore
├── README.md
├── 01-Linux-Administration/
│   ├── Lab-01-Hands-on-Linux/
│   ├── Lab-02-Linux-Services-and-Users/
│   ├── Lab-03-Shell-Scripting/
│   ├── Lab-04-Finalizing-Linux-Administration/
│   ├── Case-Study-01-Task-Automation-at-cron/
│   └── Case-Study-02-Firewalld-Management/
├── 02-Python-Fundamentals/
└── 03-Docker/
    ├── Lab-06-Docker-Part-1/
    │   ├── README.md
    │   ├── index.html
    │   └── Screenshots/
    ├── Lab-07-Networking-and-Web-Apps/
    ├── Lab-08-Docker-Compose/
    └── Case-Study-05-Docker-Bridge-Routing/
        ├── README.md
        └── Screenshots/
~~~

## Learning Progress

| Module | Directory | Status | Topics |
|---|---|---|---|
| **01. Linux Administration & Bash** | [01-Linux-Administration](./01-Linux-Administration) | Completed | Linux fundamentals, files and permissions, users and groups, package management, systemd services, SSH, Bash scripting, cron, at, and firewalld. |
| **02. Python Fundamentals** | [02-Python-Fundamentals](./02-Python-Fundamentals) | Content upload pending | Python basics, data structures, control flow, functions, file handling, modules, and object-oriented programming. |
| **03. Docker** | [03-Docker](./03-Docker) | In Progress | Docker images, container lifecycle, custom bridge networking, containerized web applications, Docker Compose, multi-container services, and persistent data. |

## Labs & Case Studies

### 01 — Linux Administration & Bash

- [Lab 01: Hands-on Linux Fundamentals](./01-Linux-Administration/Lab-01-Hands-on-Linux) — file and directory operations, hidden files, permissions, and user/group basics.
- [Lab 02: Linux Services and Users](./01-Linux-Administration/Lab-02-Linux-Services-and-Users) — APT package management, systemd service checks, OpenSSH, and account password status.
- [Lab 03: Shell Scripting](./01-Linux-Administration/Lab-03-Shell-Scripting) — Bash input, conditions, loops, functions, package checks, and system information.
- [Lab 04: Finalizing Linux Administration](./01-Linux-Administration/Lab-04-Finalizing-Linux-Administration) — access control, SSH hardening, services, firewall rules, automation, and scheduling.
- [Case Study 01: Task Automation with cron](./01-Linux-Administration/Case-Study-01-Task-Automation-at-cron) — recurring and one-time job scheduling, execution checks, and queue management.
- [Case Study 02: firewalld Management](./01-Linux-Administration/Case-Study-02-Firewalld-Management) — firewall zones, runtime and permanent rules, service/port control, and ingress hardening.

### 02 — Python Fundamentals

The module outline is available in [02-Python-Fundamentals](./02-Python-Fundamentals). Practical exercises will be added as they are published.

### 03 — Docker

- [Lab 06: Docker Part 1 – Getting Started](./03-Docker/Lab-06-Docker-Part-1) — Docker image pull and cleanup, container lifecycle, logs, exec, inspect, port mapping, file copy, and resource monitoring.
- [Lab 07: Networking and Web Apps](./03-Docker/Lab-07-Networking-and-Web-Apps) — custom Nginx and Flask images, Dockerfiles, user-defined bridge networking, container DNS, and docker commit.
- [Lab 08: Docker Compose](./03-Docker/Lab-08-Docker-Compose) — multi-container application stacks with Apache, MongoDB, PostgreSQL, Adminer, MySQL, phpMyAdmin, WordPress, Flask, and Redis.
- [Advanced Docker Case Study 05: Routing Between Two Bridge Networks](./03-Docker/Case-Study-05-Docker-Bridge-Routing) — static IP addressing, a dual-homed Linux router container, IPv4 forwarding, static routes, iptables, and bidirectional connectivity tests.

## Environments & Tools

**Operating systems**
- Rocky Linux 9
- Ubuntu Server (including Ubuntu 22.04+ in relevant exercises)

**Linux administration and scripting**
- Bash
- systemd
- apt
- cron and at
- firewalld
- OpenSSH

**Containerization**
- Docker Engine
- Dockerfiles
- Docker Compose
- Docker bridge networks
- Nginx, Apache, Flask, MongoDB, PostgreSQL, MySQL, Redis, and related tools used in the labs

**Virtualization**
- VMware Workstation

## How to Explore

1. Open a module from the **Learning Progress** table.
2. Choose a lab or case study.
3. Read its README for the objective, environment, steps, commands, and verification details.
4. Review the included screenshots and configuration files where available.

> These are practical learning exercises. Review each command and adapt paths, usernames, ports, and service names to your own environment before running it.

## Author

**Khaled Ashraf**  
*Communications & Computer Engineering Student | Cloud & DevOps Enthusiast*

- GitHub: [@khaled-Ashraf0](https://github.com/khaled-Ashraf0)
- LinkedIn: [khaled-ashraf0](https://linkedin.com/in/khaled-ashraf0)
