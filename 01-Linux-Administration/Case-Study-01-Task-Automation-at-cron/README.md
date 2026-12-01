# Case Study 01: Automated Job Scheduling with `at` and `cron`

This Ubuntu Server case study demonstrates one-time scheduling with `at`, recurring scheduling with `cron`, checking job queues, verifying execution, and safely removing only the test jobs created for this exercise.

> **Safety:** Run this in a lab VM. The commands below create files under `/tmp` and add entries to the current user's crontab. Do not delete the entire crontab on a shared or production account.

## 1. Prerequisites and Service Checks

Install the scheduling tools if they are not already present:

```bash
sudo apt update
sudo apt install -y at cron

sudo systemctl enable --now atd
sudo systemctl enable --now cron

command -v at
systemctl is-active atd
systemctl is-active cron
```

On Ubuntu, the service names are normally `atd` and `cron`.

## 2. One-Time Jobs with `at`

Schedule a command to run two minutes from now:

```bash
echo "date >> /tmp/at-test.txt" | at now + 2 minutes
```

List the pending jobs and inspect the queue:

```bash
atq
```

After the scheduled time, verify that the command ran:

```bash
test -f /tmp/at-test.txt && cat /tmp/at-test.txt
```

### Cancel a Pending Job Safely

Create a job for five minutes from now:

```bash
echo "echo 'This job should not run' > /tmp/cancel-test.txt" | at now + 5 minutes
atq
```

Read the job ID from the `atq` output, then replace `JOB_ID` below with that number:

```bash
atrm JOB_ID
atq
```

Verify after five minutes that `/tmp/cancel-test.txt` was not created.

## 3. Recurring Jobs with `cron`

Check the cron service:

```bash
systemctl status cron --no-pager
```

Inspect the current user's crontab before editing it:

```bash
crontab -l
```

Open the editor:

```bash
crontab -e
```

Add these two sample lines only if they are not already present. The first runs every minute; the second runs daily at 02:00:

```cron
* * * * * date >> /tmp/cron-test.txt
0 2 * * * echo 'Daily maintenance completed' >> /tmp/daily-task.txt
```

Save and exit, then verify the installed entries:

```bash
crontab -l
```

> **Repeatability note:** Check for these entries before adding them again. Adding the same cron line repeatedly creates duplicate scheduled jobs.

After one or more minutes, verify the recurring job:

```bash
tail -n 5 /tmp/cron-test.txt
```

The daily job can be verified after 02:00 server-local time by checking:

```bash
cat /tmp/daily-task.txt
```

![Cron execution output](./screenshots/cron-execution-output.png)

## 4. Safe Cleanup — Remove Only These Test Entries

**Do not use `crontab -r` for this exercise.** It removes the current user's entire crontab, including jobs that may belong to other tasks.

Edit the current user's crontab:

```bash
crontab -e
```

Remove only the two lines added in this case study:

```cron
* * * * * date >> /tmp/cron-test.txt
0 2 * * * echo 'Daily maintenance completed' >> /tmp/daily-task.txt
```

Save and exit, then verify the remaining crontab:

```bash
crontab -l
```

Remove only the temporary output files created by this lab:

```bash
rm -f /tmp/at-test.txt /tmp/cancel-test.txt /tmp/cron-test.txt /tmp/daily-task.txt
```

![Crontab list](./screenshots/crontab-list.png)

## 5. Troubleshooting

- **`at: command not found`:** Install the `at` package and confirm that `atd` is active.
- **Job stays in the queue:** Check the job time, system time, and `systemctl status atd`.
- **Cron output is missing:** Confirm the entry with `crontab -l`, check `systemctl status cron`, and remember that cron uses the machine's local time.
- **Command works in the terminal but not in cron:** Use absolute paths and redirect standard output and errors to a log file while troubleshooting.
- **A cleanup command removes unrelated jobs:** Restore only from a known backup; avoid blanket crontab deletion.

## 6. What I Learned

- `at` schedules a one-time command; `cron` schedules recurring commands.
- `atq` lists pending one-time jobs and `atrm` cancels a selected job by ID.
- A user's crontab is separate from system cron configuration.
- Cleanup should remove only the resources created by the lab, not unrelated configuration.
