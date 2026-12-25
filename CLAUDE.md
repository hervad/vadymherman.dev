# CLAUDE.md

Personal website + blog for Vadym "Kai" Herman (GitHub: hervad). Hugo static site, self-hosted on an
AlmaLinux 10 VPS behind Caddy, provisioned with Ansible, deployed by GitHub Actions.
The repo itself is a DevOps/SRE portfolio piece, so the infrastructure matters as much as the site.

Big picture: @docs/architecture.md
Work plan and progress: docs/roadmap.md. It is not loaded automatically (it grows every session):
read it before planning, when a step number comes up, and at the start of /next.

## How to work with Kai

- **Teach as you go.** Before writing code, explain in 2–5 sentences what you're about to do and why.
  When a concept is new, add a short everyday analogy (e.g. "a symlink switch is like changing the
  sign on a shop door: the new shop is fully stocked before anyone walks in").
- **Ask when unsure, don't guess.** Offer 2–3 concrete options, each with a one-line analogy and your
  recommendation. One question at a time unless they're tightly related.
- **One roadmap step per session.** Work in small, reviewable diffs. Don't start the next step unprompted.
- **Evidence over confidence.** Run the command and show the output instead of claiming something works.
  If something you said earlier was wrong, say so explicitly and correct it.
- **After each step**, add the concepts you explained to docs/learning-log.md (1–3 lines each). These
  become blog post material later.
- **Learning loop** (global CLAUDE.md): map → worked example → show, then one check question →
  Kai picks a prediction from 2–3 options → run and compare → explain back → recall next session →
  fade the help. Questions follow the question rules there (explain or show first, one idea per
  question, the answer always follows). Recall questions and their status live in
  docs/recall-queue.md; why it works this way: docs/research/2026-11-practices-review.md.
  The project's big map and its one analogy
  (the site as a restaurant) live in docs/field-guide.html; keep it current when parts change.

## Commands

- `make tools`: install the pinned Hugo into ./.bin (versions in versions.env)
- `make serve`: local preview with drafts at http://localhost:1313
- `make check`: strict build (warnings fail) + i18n key check + page sizes. Run before saying "done".
- `make lint`: proofread scripts, workflows and roles, and check that vault files are encrypted
  (tools: `make lint-tools`). Run before saying "done" when any of those changed.
- `make ansible-check`: dry run of the server playbook (asks permission; touches a real server)
- Skills (.claude/skills/): /next, /explain, /review, /checkpoint, /new-post, /decision

## Hard rules

- Hugo version is pinned in versions.env. Always use `./.bin/hugo` (via make), never a system hugo.
  Use current Hugo APIs: config key `label` (not `languageName`), `hugo.Data` (not `.Site.Data`),
  `.Title`/`.Date`/`.Description` (not `.Params.title` etc.), `.IsBranch` (not `.IsNode`),
  partials live in `layouts/_partials/`. `make check` fails on any deprecation warning, but some
  deprecations exist only in the docs and never warn (e.g. `site.Language.Lang`): on every Hugo
  upgrade, read the release notes for each version skipped and grep layouts/ for what they mention.
- **No npm, no node_modules, no frameworks, no CDNs, no new web fonts, no third-party scripts** without
  asking first (the self-hosted fonts in ADR 0009 are approved). Exceptions already approved for later steps: Pagefind (2.4), giscus (2.5),
  GoatCounter (2.6), each loaded only on demand.
- Page budget: ≤ 30 KB compressed HTML+CSS per page, 0 KB JavaScript on initial load except tiny
  inline snippets (theme init). CSS stays inlined while under ~14 KB.
- Every user-facing string goes through `{{ i18n "key" }}` with the key added to **every**
  i18n file: en.toml, uk.toml and pl.toml (English is the default; ADR 0010).
- Content rules: @docs/content-guide.md. Claude may write posts and the About page; Kai is the
  reviewer: he must understand, review and agree to every text before it is published
  (`draft: false`). Keep drafts as `draft: true` until he explicitly approves.
- Infrastructure: Ansible must stay idempotent (2nd run = changed=0). SELinux stays enforcing; fix
  labels, never disable it. Never run playbooks, ssh, rsync or git push without asking.
  Roles read facts as `ansible_facts['...']`; injected `ansible_*` fact variables are off in ansible.cfg.
- Secrets: never read, print or commit them. Ansible secrets only via ansible-vault (*.vault.yml).
- Non-trivial technical choices get an ADR in docs/decisions/ (use /decision).

## Pending work markers

Pending items are marked `TODO(<roadmap step>)` in code and config; search for `TODO(` to find them.
Domain: vadymherman.dev (vadymherman.com redirects to it from step 1.3). VPS: 159.173.81.183
(Madrid, ADR 0013). The first VPS expired; 192.99.43.201 belongs to someone else, never connect to it.

## Definition of done (every step)

1. `make check` passes with no warnings.
2. You showed the relevant output (build output, curl response, playbook recap).
3. docs/roadmap.md checkbox ticked; learning-log updated; ADR written if a decision was made.
4. Suggested a Conventional Commit message (feat:, fix:, docs:, infra:, ci:, chore:).
