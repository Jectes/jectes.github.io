---
title: 'Android Sideloading: Following the Evidence'
date: 2026-11-10 23:12:15 -0500
categories:
- Security
- Lab Analysis
tags:
- android
- mobile-security
- sideloading
- evidence-analysis
- andro-rat
description: An Android emulator lab tracing APK delivery, network evidence, and the limits of a claimed execution chain.
case_study: true
outcome: Delivery and session artifacts reviewed; full sequence unverified
date_basis: First commit containing this case in Ethical-Hacking-Labs, converted to America/New_York; lab execution date not established.
source_repository: https://github.com/Jectes/Ethical-Hacking-Labs
source_path: android apk sideloading analysis/README.md
source_commit: 3a086431acb2d67aeb09268f3d94d914043838cb
source_url: https://github.com/Jectes/Ethical-Hacking-Labs/blob/3a086431acb2d67aeb09268f3d94d914043838cb/android%20apk%20sideloading%20analysis/README.md
permalink: /posts/android-sideloading-evidence-analysis/
last_modified_at: '2026-12-17'
toc: true
---

This Android emulator exercise produced evidence of an APK build, a browser download prompt, an HTTP request, and a separately captured emulator session. The review also identified an important evidence gap: **the artifacts do not establish one continuous, verified path from the built package to the captured session**.

**Date:** November 10, 2026 is the date of the first commit containing this case in Ethical-Hacking-Labs, displayed in America/New_York time. It is not a confirmed lab execution date.

## Problem and objective

I examined a controlled APK sideloading scenario to understand the decisions involved in delivering an application outside the ordinary app-store workflow. The original question was whether the lab package would progress from download to execution and produce an observable connection.

The case study focuses on what the available artifacts actually support. It also records what additional evidence would have been required to confirm the complete sequence.

## Environment and scope

| Area | Lab configuration |
| --- | --- |
| Host | Kali Linux |
| Test device | Android Studio emulator configured as a virtual Android 8 device |
| Browser | Chrome |
| Application test tooling | AndroRAT |
| Delivery service | Local Apache HTTP Server |
| Evidence | Package build, service status, waiting receiver, download prompt, HTTP headers, and a separate session capture |

The lab used self-operated infrastructure and a virtual handset. Network identifiers in the published screenshots were redacted.

## Investigation and evidence

### 1. Identify the package and delivery evidence

The package-build screenshot reports that an APK was built and signed as `click.apk`. The server-status artifact in the original report shows Apache active on the lab host.

![Terminal output reports that the lab package was built and signed as click.apk; the local path is covered.]({{ '/assets/img/case-studies/android-sideloading/package-status.png' | relative_url }})
_Figure 1. The build artifact names the package `click.apk`._

The emulator's browser then offered a 2.22 MB download named `Ghosts.apk`.

![The Android download prompt offers Ghosts.apk as a 2.22 MB file with Cancel and Download options.]({{ '/assets/img/case-studies/android-sideloading/android-download-prompt.png' | relative_url }})
_Figure 2. The browser prompt names a different file, `Ghosts.apk`._

Those filenames are relevant to the evidence review. A rename could explain the difference, but the report contains no package hash or other verification linking them. I therefore treat the build and the download prompt as separate observed artifacts.

### 2. Review the network capture

The recorded HTTP request contains a user-agent reporting Android 8.1.0 and a header identifying a Chromium WebView shell. It demonstrates that the host received a request containing those headers.

![A redacted HTTP GET request includes an Android 8.1.0 user-agent and an org.chromium.webview_shell header.]({{ '/assets/img/case-studies/android-sideloading/inbound-request.png' | relative_url }})
_Figure 3. The HTTP request supplies network evidence, but does not identify the package that caused it._

A request alone does not prove that a particular APK was installed or executed. The artifact has to be correlated with package identity and device activity before it can support that stronger conclusion.

### 3. Assess the separate session capture

A further terminal screenshot shows a greeting for an Android SDK x86 device and an idle interpreter prompt.

![A separate terminal capture greets an Android SDK x86 device and shows an idle interpreter prompt; connection details are covered.]({{ '/assets/img/case-studies/android-sideloading/android-emulator-session.png' | relative_url }})
_Figure 4. The session greeting is visible, while the link to the earlier package and request remains unverified._

The original evidence does not show camera access, message retrieval, persistence, or other follow-on activity. None of those capabilities is claimed as a demonstrated result.

## Validation and limits

| Evidence | What it supports | What remains unresolved |
| --- | --- | --- |
| Build output | A package named `click.apk` was reported built and signed. | Whether it is the file offered in the browser. |
| Download prompt | The emulator was offered `Ghosts.apk`. | Installation approval and subsequent execution. |
| HTTP request | A request reached the host with Android/WebView headers. | Which package or browser action produced it. |
| Session greeting | A separate Android SDK x86 session was captured. | A continuous link to the build, download, and HTTP artifacts. |

The package installer's decision and any Play Protect verdict were not recorded. As a result, the report does not demonstrate a successful security-control bypass or a fully verified device-compromise chain.

## Defensive recommendations and next evidence

The original review recommended limiting unknown-source installations, verifying the publisher, reviewing requested permissions, and keeping the device and its security protections current. These recommendations address the trust decision around installation; they were not evaluated as comparative controls in this exercise.

To improve the analysis, a repeat lab would need a consistent package identifier and cryptographic hash, a timestamped record of installation and execution, and correlated device and network logs. That would allow each observation to be tied to the same artifact. These are proposed follow-up steps, not work already completed.

## Lessons learned

Collecting screenshots is only the beginning of evidence analysis. A useful report explains which artifact supports each conclusion and where the chain stops. Here, the filename mismatch and separate connection captures changed the result from a broad compromise claim into a more precise assessment of observed delivery and session evidence.

## Source and date record

This article is adapted from my [original Android sideloading case study](https://github.com/Jectes/Ethical-Hacking-Labs/blob/3a086431acb2d67aeb09268f3d94d914043838cb/android%20apk%20sideloading%20analysis/README.md). Its date follows the [first commit containing this case in Ethical-Hacking-Labs](https://github.com/Jectes/Ethical-Hacking-Labs/commit/8d48c802c34054cd95026f69942c566565a3a590): **November 10, 2026, in America/New_York**. The source does not independently establish a lab execution date.
