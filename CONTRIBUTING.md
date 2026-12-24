# Contributing

This page shows how to add a finding, a personal lesson, or a skill.

Contributions are welcome as pull requests. Every entry must follow [PUBLISHING-RULES.md](PUBLISHING-RULES.md): it's about something you own, it's already fixed, and it has no identifiers.

## Layout

```
README.md              overview and index of every entry
PUBLISHING-RULES.md    what may be published
CONTRIBUTING.md        this page
findings/              app and project findings, F-NNN-short-slug.md
personal/              personal-security lessons, P-NNN-short-slug.md
skills/                agent skills, skills/<name>/SKILL.md
templates/             templates and the redaction guide
scripts/               scrub check, generic patterns, and scrub tests
```

## Add a finding

1. Copy `templates/finding.md` to `findings/F-NNN-short-slug.md`, using the next unused number.
2. Fill in every section and the front matter. Delete the placeholders.
3. Run the pre-publish checklist in `PUBLISHING-RULES.md`.
4. Add a row to the findings table in `README.md`.

## Add a personal lesson

1. Copy `templates/personal-lesson.md` to `personal/P-NNN-short-slug.md`, using the next unused number.
2. Fill in the risk, what was done, how to verify, and common mistakes.
3. Use generic terms only. No vendor, product, device, carrier, registrar, email provider, or password manager names.
4. Run the pre-publish checklist, including the private denylist scan.
5. Add a row to the personal table in `README.md`.

## Add a skill

1. Create `skills/<short-skill-name>/`.
2. Copy `templates/skill-SKILL.md` into it as `SKILL.md`.
3. Fill in the front matter `name` and `description`, then the rules and checks.
4. Run the pre-publish checklist.
5. Add the skill to the skills list in `README.md`.

## Before you commit

```sh
scripts/scrub-check.sh
scripts/test-scrub-check.sh
scripts/scrub-check.sh --denylist /path/outside/the/repo/private-denylist.txt
git -c user.name="<your name>" -c user.email="<your own no-reply address>" commit
git log -1 --format='%an <%ae> | %cn <%ce>'
```

The maintainer's own author rule is in `PUBLISHING-RULES.md`.
