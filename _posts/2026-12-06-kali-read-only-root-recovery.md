---
title: Recovering Kali Linux from a Read-Only Root Filesystem
description: 'A filesystem and service recovery case: restoring write access and the desktop while keeping the unresolved root cause explicit.'
date: 2026-12-06
last_modified_at: '2026-12-17'
categories:
- Systems Administration
- Linux
tags:
- kali-linux
- troubleshooting
- filesystems
- ext4
- systemd
- lightdm
case_study: true
outcome: Desktop and write access restored; lasting fix pending
date_basis: Incident date explicitly recorded in the source case study as December 6, 2026; no incident time was recorded.
source_repository: https://github.com/Jectes/Linux-Administration-Labs
source_url: https://github.com/Jectes/Linux-Administration-Labs/blob/5793e014b46c7713af3299e19f4355a6170d24aa/case-studies/kali-read-only-root/README.md
source_commit: 5793e014b46c7713af3299e19f4355a6170d24aa
source_blob_sha: 21e0f1d5aae975fc243f4efeb340efdbe5a0bcf9
first_documented_at: 2026-12-06 18:14:28 -0500
permalink: /posts/kali-read-only-root-recovery/
toc: true
---

**Current status:** Kali's desktop was restored after remounting its root filesystem read-write and restarting LightDM. I also reported that Windows booted without its black screen afterward. The reason Kali was read-only, the connection to the Windows improvement, and a lasting fix remain unconfirmed.

**Date and evidence:** The original case study records the incident date as December 6, 2026. The report was added to GitHub that day; no incident time was recorded. The commands and observations below preserve that source record.

## Problem

Kali started at a text terminal instead of its graphical desktop. Zsh could not update its history and reported a `read-only file system` error. LightDM and several other services had failed.

Because I had previously recovered from a graphics problem in [the earlier graphics recovery]({{ '/posts/kali-black-screen-recovery/' | relative_url }}), I initially suspected another NVIDIA issue. The shell's write error gave me a different lead: check the filesystem before changing drivers again.

My goal was to regain normal use of Kali from the installed system. I completed this recovery without a live USB or reinstalling Kali.

## Environment

| Component | Configuration in this incident |
| --- | --- |
| Operating systems | Kali Linux and Windows 11 in a dual-boot setup |
| Kali root partition | `/dev/nvme1n1p4` mounted at `/` |
| Filesystem | ext4 |
| Graphical login manager | LightDM |
| Shell | Zsh |
| Existing boot setting | `module_blacklist=nouveau` from the earlier graphics recovery |
| Windows context | BitLocker enabled; a Windows black screen had also been reported |

The partition name belongs to this machine. The dual-boot configuration does not, by itself, establish that both operating systems occupy the same physical drive.

This write-up uses the troubleshooting conversation and screen photographs. Selected output is transcribed below, with only the fields needed to explain the diagnosis. The Windows outcome comes from my follow-up report.

## Investigation

### 1. Confirm the root mount state

I checked the source, filesystem type, and mount options:

```bash
findmnt -no SOURCE,FSTYPE,OPTIONS /
```

The output showed:

```text
/dev/nvme1n1p4 ext4 ro,relatime
```

The `ro` option established that Kali's root filesystem was read-only at the time of the check. That explained why ordinary writes were failing. A shorter command used later showed the same mount:

```bash
findmnt /
```

### 2. Check the failed services and current boot

I listed the failed units:

```bash
systemctl --failed
```

The screenshot showed these five services:

| Failed unit | Function |
| --- | --- |
| `lightdm.service` | Graphical login manager |
| `networking.service` | Network interface startup |
| `plymouth-quit.service` | Boot screen termination |
| `apt-daily.service` | Daily APT download activity |
| `systemd-tmpfiles-clean.service` | Temporary directory cleanup |

LightDM's status showed repeated failures, including `status=1/FAILURE` and `Start request repeated too quickly`. This explained the missing graphical login, but did not identify the underlying reason for the failures.

I then checked errors from the current boot:

```bash
sudo journalctl -b -p err
```

The log showed `systemd-tmpfiles` failing to set permissions under `/var/log/journal` because of a `Read-only file system` error. That was direct evidence that the mount state was interfering with startup work.

Other messages included ACPI errors, an SSH generator crash, and the existing Nouveau blacklist. I did not establish that those messages caused the read-only state. The failed-services list also did not prove that every failure shared one cause.

### 3. Review the boot and mount configuration

I checked the kernel command line:

```bash
cat /proc/cmdline
```

The relevant boot options included:

```text
ro quiet module_blacklist=nouveau splash
```

The boot argument `ro` requests an initially read-only root mount. It can be part of normal startup; its presence alone does not explain why the installed system was still read-only at the terminal. The early boot remount service applies the configured filesystem options.[^boot][^remount-service]

I also read the mount configuration:

```bash
cat /etc/fstab
```

The root entry included `errors=remount-ro`. That option tells ext4 to switch to read-only operation when it encounters filesystem errors. Seeing the option in the configuration does not prove that an error triggered it during this boot.[^ext4]

### 4. Examine the remount service

I checked `systemd-remount-fs.service` with `systemctl status`, `systemctl cat`, `systemctl is-enabled`, and `systemctl show`. The observations needed careful interpretation:

| Observation | What it established |
| --- | --- |
| `inactive (dead)` | The service was inactive when inspected. It did not explain why. |
| `static` | The unit had no normal enablement instructions; this was not evidence of a broken service.[^systemctl] |
| `ConditionResult=no` and `Result=success` | These properties alone did not establish that the service had run or been skipped during this boot. |
| `Conditions=[unprintable]` | That command did not display readable condition details. It was not a diagnosis. |
| Prior successful remount log entries | Earlier boots had recorded successful runs. Those entries did not establish what happened in this boot. |

I initially treated `ConditionResult=no` as proof that a condition had skipped the service. That conclusion was too strong. Systemd records when conditions are evaluated; a zero condition timestamp means they have never been checked. The condition result needs that context and the current boot log before it can explain a skipped start.[^conditions]

The root mount status also displayed `masked-runtime`, and a warning said its configuration had changed on disk. Those remained investigation clues. I did not establish a connection between them and the read-only state.

### 5. Keep the filesystem checks in perspective

`tune2fs -l` reported a clean filesystem state. A check with `fsck.ext4 -n` against the mounted root partition also printed `clean`.

Those results did not confirm a full integrity check or a healthy SSD. The `-n` option avoids repairs, but the upstream filesystem checker warns that results from a mounted filesystem are not valid. A short clean result is not evidence that a complete scan ran.[^e2fsck]

No filesystem repair was performed in this session.

## Troubleshooting hurdles

Several command-entry and log-viewing issues slowed the investigation:

- **The mount output columns belong together.** `SOURCE,FSTYPE,OPTIONS` has no spaces after the commas. `findmnt /` was easier to enter.
- **Long logs hid the useful evidence.** `journalctl -b` limited the view to the current boot. Inside its pager, `/` searches, lowercase `n` moves to the next match, and `q` exits.
- **A unit name beginning with a hyphen needs an option separator.** The working root-mount status command was `systemctl status -- -.mount`.
- **Status fields need context.** Repeating service checks did not establish the boot failure's cause. The clearest evidence was the read-only mount and the resulting write errors.

The commands used for the recovery below are shown separately and do not require a pipe symbol.

## Solution

This section records the recovery action that worked on my system. A read-write remount changes the live filesystem state and allows writes; it is not a non-writing test or a filesystem repair.[^mount] Evidence of active storage or filesystem errors would need investigation before repeating it.

### 1. Restore write access to Kali's root filesystem

From the terminal, I ran:

```bash
sudo mount -o remount,rw /
```

The command returned without an error. Its target was the existing Kali root mount.

### 2. Verify the changed mount options

I checked the result:

```bash
findmnt /
```

The output showed:

```text
TARGET SOURCE         FSTYPE OPTIONS
/      /dev/nvme1n1p4 ext4   rw,relatime,errors=remount-ro
```

The change from `ro` to `rw` confirmed that the root filesystem was writable again. The `errors=remount-ro` policy was still present.

### 3. Restart the graphical login manager

After verifying the mount, I ran:

```bash
sudo systemctl restart lightdm
```

The graphical desktop returned, and I confirmed that Kali was usable again.

This sequence supports filesystem writability as an immediate blocker in the Kali recovery. It does not identify why the filesystem was read-only in the first place.

## Validation and outcome

| Check | Recorded result |
| --- | --- |
| Kali root mount before recovery | `ro,relatime` |
| Kali root mount after recovery | `rw,relatime,errors=remount-ro` |
| Graphical desktop | Restored after restarting LightDM; confirmed during the session |
| Windows startup afterward | I reported that Windows also booted without a black screen |
| Other previously failed services | A complete follow-up check was not recorded |
| Kali startup after another normal reboot | Not verified in this record |
| Exact cause of the read-only state | Not established |
| Permanent corrective configuration | Not applied or verified |

**Two systems were working again after this session.** The documented intervention was on Kali: restoring root filesystem writes and restarting LightDM. Windows also improved afterward, but the session did not establish how that result related to the Kali recovery.

There were no Windows partition, BitLocker, GRUB, or graphics-driver changes in this recovery. The earlier NVIDIA work is documented in [Restoring Kali Linux Graphical Startup]({{ "/posts/kali-black-screen-recovery/" | relative_url }}).

### Permanent fix status

This is a confirmed recovery with an open root-cause investigation. A lasting fix needs evidence of what prevented normal writable startup, followed by verification after reboot.

The remaining work is to examine the remount service's current boot journal, condition timestamps, unit overrides, and generated dependencies; identify any specific configuration or filesystem problem; and correct that finding. A later check should confirm that `/` is writable and the graphical desktop starts without manual recovery. The other failed services also need a follow-up check.

I have not added an automatic `mount -o remount,rw /` startup command or changed the boot argument to force writable startup. Those changes would not, by themselves, explain the original failure.

## Lessons learned

- **The same visible symptom can have a different cause.** My earlier black screen required graphics troubleshooting. This recovery began with a shell write error and a mount-state check.
- **Check shared prerequisites when several services fail.** The read-only root filesystem affected normal startup operations and needed attention before another driver installation.
- **Verify the action's result.** A command returning quietly was followed by `findmnt /`, then a check that the graphical desktop actually returned.
- **Record observations separately from explanations.** A service property, a clean filesystem flag, and a Windows improvement each needed context before becoming a root-cause claim.
- **Recovery and prevention need separate evidence.** This session restored access. A lasting correction still requires investigation and a later normal-boot check.

## Technical references

The incident observations come from my own troubleshooting record. These upstream references explain the command and service behavior used to interpret them.

[^boot]: Linux kernel documentation, [kernel command-line parameters](https://docs.kernel.org/admin-guide/kernel-parameters.html), including `ro` and `module_blacklist`.
[^remount-service]: systemd, [systemd-remount-fs.service](https://www.freedesktop.org/software/systemd/man/latest/systemd-remount-fs.service.html).
[^ext4]: Linux kernel documentation, [ext4 mount options](https://docs.kernel.org/admin-guide/ext4.html), including `errors=remount-ro`.
[^systemctl]: systemd, [systemctl](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html), including unit states and `is-enabled` results.
[^conditions]: systemd, [D-Bus unit properties](https://www.freedesktop.org/software/systemd/man/latest/org.freedesktop.systemd1.html), including `ConditionTimestamp` and `ConditionResult`.
[^e2fsck]: E2fsprogs, [upstream e2fsck manual](https://kernel.googlesource.com/pub/scm/fs/ext2/e2fsprogs/+/refs/heads/maint-1.47/e2fsck/e2fsck.8.in), including mounted-filesystem limitations and `-n`.
[^mount]: util-linux, [upstream mount manual](https://kernel.googlesource.com/pub/scm/utils/util-linux/util-linux/+/refs/tags/v2.41.1/sys-utils/mount.8.adoc), including `remount` and `rw`.

## Source record

This report is migrated from my existing public Linux case study. The pinned revision preserves its recorded incident date and unresolved findings.

- [Original case study at the source revision](https://github.com/Jectes/Linux-Administration-Labs/blob/5793e014b46c7713af3299e19f4355a6170d24aa/case-studies/kali-read-only-root/README.md)
- [Documentation commit — December 6, 2026](https://github.com/Jectes/Linux-Administration-Labs/commit/5793e014b46c7713af3299e19f4355a6170d24aa)
- [Related case: restoring graphical startup]({{ '/posts/kali-black-screen-recovery/' | relative_url }})

