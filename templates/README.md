# Templates

Reusable starting points for security write-ups. Copy them into your own repository and adapt them. They are MIT licensed, like the rest of this repo.

| File | Use it for |
|---|---|
| [finding.md](finding.md) | A write-up of a security problem you found and fixed in an app or project |
| [personal-lesson.md](personal-lesson.md) | A short lesson about personal security: accounts, email and DNS, phone numbers, devices |
| [skill-SKILL.md](skill-SKILL.md) | A skill for an AI coding agent, saved as `skills/<skill-name>/SKILL.md` |
| [REDACTION-GUIDE.md](REDACTION-GUIDE.md) | Step-by-step instructions, written for people and AI agents, to strip identifiers before publishing |

## How to use them

1. Copy the template you need into your repository.
2. Rename it with the next unused number and a short slug, for example `findings/F-NNN-short-slug.md` or `personal/P-NNN-short-slug.md`. For a skill, create a folder named after the skill and save the file as `SKILL.md` inside it.
3. Fill in every section. Delete the placeholder text.
4. Run the steps in [REDACTION-GUIDE.md](REDACTION-GUIDE.md) before you commit.
5. Add the entry to your README index.

## Suggested layout

```
findings/     app and project findings, F-NNN-short-slug.md
personal/     personal-security lessons, P-NNN-short-slug.md
skills/       agent skills, skills/<name>/SKILL.md
templates/    these templates
scripts/      optional checks, such as a scrub check
```

## Make them yours

- Write your own publishing rules. [PUBLISHING-RULES.md](../PUBLISHING-RULES.md) in this repo is one example.
- Change the sections if your entries need different ones, but keep the same sections across entries so readers know where to look.
- Keep a private list of your own identifiers outside the repository, and scan against it before every publish.
