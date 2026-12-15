# Simulasi Codex 1.0 — KIBAR Lite

This is an isolated, static QA mock at `/qa-mock.html`. It is not the KIBAR Lite v7.0 application.

## Safety boundary
- Synthetic, embedded sample records only.
- No Supabase SDK, production URL, credentials, fetch/XHR, or backend integration.
- Form submissions remain in browser memory and disappear on reload.
- Do not enter real farmer, animal, or personal information.

## Preview
After the pull request receives a hosting Deploy Preview, open the preview URL with `/qa-mock.html`.

## Automated QA
GitHub Actions installs Playwright and Chromium, tests search/filter/reset/card selection/PKB/birth flows at HP and tablet viewports, checks JavaScript errors and external requests, and uploads six screenshots as an artifact.

This branch is based on the approved v7.0 baseline commit, but only adds this isolated mock and its QA runner. Do not merge without owner approval.
