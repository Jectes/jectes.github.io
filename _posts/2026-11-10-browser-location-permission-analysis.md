---
title: Browser Location Disclosure After Permission Approval
date: 2026-11-10 23:12:15 -0500
categories:
- Security
- Lab Analysis
tags:
- browser-security
- privacy
- geolocation
- permissions
- evidence-analysis
description: A controlled phone test showing how a browser permission decision led to recorded location data.
case_study: true
outcome: Location fields recorded after permission approval
date_basis: First commit containing this case in Ethical-Hacking-Labs, converted to America/New_York; lab execution date not established.
source_repository: https://github.com/Jectes/Ethical-Hacking-Labs
source_path: browser location disclosure lab/README.md
source_commit: 3a086431acb2d67aeb09268f3d94d914043838cb
source_url: https://github.com/Jectes/Ethical-Hacking-Labs/blob/3a086431acb2d67aeb09268f3d94d914043838cb/browser%20location%20disclosure%20lab/README.md
permalink: /posts/browser-location-permission-analysis/
last_modified_at: '2026-12-17'
toc: true
---

After I approved a location request on my test phone, the lab host recorded latitude, longitude, and a reported accuracy estimate. **The disclosure depended on an explicit browser permission decision.** The evidence shows the permission prompt and the returned fields; it does not demonstrate a bypass of the browser's permission model.

**Date:** November 10, 2026 is the date of the first commit containing this case in Ethical-Hacking-Labs, displayed in America/New_York time. It is not a confirmed lab execution date.

## Problem and objective

I used a location-themed test page to examine how a familiar request for nearby information could lead a person to share sensitive location data. The objective was to connect the phone's visible permission decision with the evidence received by the lab host.

This exercise also distinguished the reported location accuracy from independently measured accuracy. That distinction matters when presenting a finding or explaining the practical limits of a captured artifact.

## Environment and scope

| Area | Lab configuration |
| --- | --- |
| Host | Kali Linux |
| Test tooling | Seeker |
| Connectivity | Temporary ngrok tunnel to the researcher-operated page |
| Device | Researcher-owned Android phone |
| Interaction | Researcher opened the test link and approved the browser location request |
| Evidence | Tunnel activity, browser permission prompt, and redacted device/network/location fields |

The researcher operated the page, tunnel, and phone interaction. Published screenshots cover identifying URL, IP, device, and location values.

## Investigation and evidence

### 1. Establish the page visit

The original report records the lab service and a temporary tunnel before the phone visited the page. A later request-log screenshot lists successful GET and POST requests. This establishes recorded web activity associated with the test, but the request log alone does not describe the permission decision.

### 2. Document the decision on the phone

The mobile browser presented three choices: allow location while visiting the site, allow it this time, or never allow it. I approved the request during the controlled interaction.

![The browser requests device location and offers Allow while visiting the site, Allow this time, and Never allow.]({{ '/assets/img/case-studies/browser-location/location-permission.png' | relative_url }})
_Figure 1. The phone displayed an explicit permission decision before the documented location disclosure._

The page's location-related theme supplied a plausible reason for the request. This provides a useful security-awareness example of how a permission prompt can feel consistent with the user's task. The lab did not measure how often other people would approve it.

### 3. Review the received data

The terminal capture lists device, network, and location fields. Latitude and longitude values are redacted. The displayed horizontal accuracy estimate is approximately **13.84 metres**.

![The lab host lists device, IP, and location fields. Identifying values are covered, while a reported accuracy of approximately 13.84 metres is visible.]({{ '/assets/img/case-studies/browser-location/recorded-fields.png' | relative_url }})
_Figure 2. The host recorded location fields after approval, along with an accuracy estimate supplied in the result._

That figure is a reported estimate, not a measured error against a surveyed or independently verified phone position. The study did not establish that the returned coordinates were accurate to 13.84 metres in practice.

## Validation and limits

| Question | Evidence-based answer |
| --- | --- |
| Was the browser permission prompt visible? | Yes. The phone displayed an explicit location request. |
| Was permission approved? | Yes, during the researcher-controlled test. |
| Were location fields recorded? | Yes. The terminal artifact includes latitude, longitude, and an accuracy estimate. |
| Was a permission bypass demonstrated? | No. The documented disclosure followed approval. |
| Was the reported accuracy independently checked? | No. The estimate was recorded without a separate location measurement. |
| Was the denial path tested? | No. The report does not establish which device or network fields would still appear after denial. |

The evidence supports a single controlled interaction. It does not establish continuous tracking, long-term permission behavior, or the decisions of other users.

## Defensive recommendations

The original review recommended checking the site origin and the reason for a location request before approving it, denying unexpected requests, and reviewing saved site permissions. Following a suspicious approval, it recommended revoking the site's permission and ending further interaction with the page.

For awareness training, the most useful detail is that a one-time approval still authorizes the requested disclosure during that interaction. Training should connect the wording on the prompt to the data being released, while avoiding unsupported claims that a page has silently compromised the operating system.

## Lessons learned

I connected a visible user decision to a concrete recorded result, then separated that result from untested assumptions. The permission prompt, returned fields, reported accuracy, and untested denial path each answer a different question. Keeping those questions separate makes the finding easier to explain and defend in a technical review.

## Source and date record

This article is adapted from my [original browser location case study](https://github.com/Jectes/Ethical-Hacking-Labs/blob/3a086431acb2d67aeb09268f3d94d914043838cb/browser%20location%20disclosure%20lab/README.md). Its date follows the [first commit containing this case in Ethical-Hacking-Labs](https://github.com/Jectes/Ethical-Hacking-Labs/commit/8d48c802c34054cd95026f69942c566565a3a590): **November 10, 2026, in America/New_York**. The source does not independently establish a lab execution date.
