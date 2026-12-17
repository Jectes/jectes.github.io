# Joseph Gonzalez — Technical Portfolio

Live website: [jectes.github.io](https://jectes.github.io/)  
Case studies: [jectes.github.io/case-studies/](https://jectes.github.io/case-studies/)

A GitHub Pages portfolio built with [Jekyll](https://jekyllrb.com/) and the [Chirpy theme](https://github.com/cotes2020/jekyll-theme-chirpy).

## Content

The homepage and Case Studies tab show complete Linux, Windows, and security reports, newest first. Categories, tags, site search, and the date archive provide other ways to browse. Each case links to the exact public source revision used for the migration.

Dates preserve a recorded incident date when available; otherwise they use the first substantive commit of that case in its source repository in the America/New_York timezone. A source note in each post explains the choice. The migration date does not replace the original date.

Original reports remain in:

- [Linux-Administration-Labs](https://github.com/Jectes/Linux-Administration-Labs)
- [Windows-Administration-Labs](https://github.com/Jectes/Windows-Administration-Labs)
- [Ethical-Hacking-Labs](https://github.com/Jectes/Ethical-Hacking-Labs)

## Add another case study

Create `_posts/YYYY-MM-DD-short-title.md` with this front matter:

```yaml
---
title: "A clear description of the problem"
date: YYYY-MM-DD
categories: [Systems Administration, Linux]
tags: [troubleshooting]
description: "A short summary of the investigation and result."
case_study: true
outcome: "The result actually verified, including a pending test if material."
date_basis: "Recorded incident date, or the first source commit when the incident date is unknown."
source_url: "https://github.com/Jectes/REPOSITORY/blob/COMMIT/path/README.md"
toc: true
---
```

Use the sections Problem, Environment, Investigation, Actions, Validation and Outcome, Lessons Learned, and Source Record. Distinguish observed results from hypotheses and future tests.

Place evidence images in `assets/img/case-studies/<case-name>/`, use descriptive alt text, and check each image before publishing. Link to original evidence without including secrets or recovery keys.

Posts marked `case_study: true` appear automatically on the case-study index. All posts appear on the dated homepage, in search, in categories/tags, and in the archive.

## Build and publish

The existing Build and Deploy workflow builds the site, checks generated internal links with HTMLProofer, and deploys to GitHub Pages on pushes to `main`. GitHub Pages should use GitHub Actions as its publishing source.

For local development, use a Ruby version supported by Chirpy (the workflow currently uses Ruby 3.4), install Bundler, then run:

```sh
bundle install
bundle exec jekyll serve
```

To check the production output:

```sh
JEKYLL_ENV=production bundle exec jekyll build
bundle exec htmlproofer _site --disable-external
```

The original welcome and projects URLs redirect to About and Case Studies. Theme attribution and the original license are retained.
