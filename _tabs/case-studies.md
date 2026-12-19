---
title: Case Studies
icon: fas fa-briefcase
order: 1
permalink: /case-studies/
toc: false
---

Practical investigations in Linux, Windows, SQL, and security. Each report explains the problem, the decisions I made, the evidence I collected, and the result I verified.

Browse by [category]({{ '/categories/' | relative_url }}), [technical topic]({{ '/tags/' | relative_url }}), or [date]({{ '/archives/' | relative_url }}).

{% assign cases = site.posts | where: 'case_study', true %}

**{{ cases.size }} case studies · Newest first**

<p class="case-date-note">Dates use the recorded incident or lab date when available. Otherwise, they use the first commit of the case in its source repository, displayed in America/New_York time. Each report identifies its date source.</p>

<div class="case-study-list">
{% for study in cases %}
  <article class="case-study-entry" aria-labelledby="case-{{ study.slug }}">
    <div class="case-meta">
      <time datetime="{{ study.date | date_to_xmlschema }}">{{ study.date | date: '%B %-d, %Y' }}</time>
      <span>{{ study.categories | join: ' / ' | escape }}</span>
    </div>
    <h2 id="case-{{ study.slug }}"><a href="{{ study.url | relative_url }}">{{ study.title | escape }}</a></h2>
    <p>{{ study.description | escape }}</p>
    <p class="case-outcome"><strong>Result:</strong> {{ study.outcome | escape }}</p>
    <p class="case-source"><a href="{{ study.source_url }}">Original evidence and notes on GitHub</a></p>
  </article>
{% endfor %}
</div>

## What these studies demonstrate

- **Systems troubleshooting:** interpreting mount state, service failures, graphics drivers, and boot configuration.
- **SQL reporting** — Checking how joins affect row counts and totals in a reservation report.
- **Verification:** checking access, encryption protection, display output, and the limits of a successful session.
- **Security analysis:** comparing browser behavior, permissions, and application evidence with what the receiver records.
- **Technical documentation:** preserving commands and evidence, explaining decisions, and identifying tests that remain open.

## Source repositories

- [Linux Administration Labs](https://github.com/Jectes/Linux-Administration-Labs)
- [Windows Administration Labs](https://github.com/Jectes/Windows-Administration-Labs)
- [Ethical Hacking Labs](https://github.com/Jectes/Ethical-Hacking-Labs)
