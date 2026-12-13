---
id: P-005
title: Protect the default branch and require approval for outside contributions
category: code-hosting
area: personal
---

# P-005: Protect the default branch and require approval for outside contributions

**Category:** code-hosting

## The risk

On a public repository, anyone can open a pull request or fork the project. Without protection, the default branch can be force-pushed or deleted, and a pull request from a stranger can start automated workflows.

## What I did

- Added a branch ruleset on the default branch that blocks force-pushes and branch deletion, with no one allowed to bypass it.
- Set workflows from outside contributors to need approval before they run.
- Checked that the only account with write access is the owner's, and that there are no deploy keys.
- Outside changes come in only through pull requests that the owner reviews and approves.

On a free plan, some code hosts only allow branch protection on public repositories, not private ones. Check which of yours are actually covered.

## How to verify

- The repository's rules or branch protection settings show the ruleset as active on the default branch.
- The list of collaborators shows only the accounts you expect.
- The workflow approval setting requires approval for outside contributors.

## Common mistakes

- Protecting only some repositories.
- Leaving bypass permissions on, which quietly weakens the rule.
- Forgetting deploy keys or old collaborators with write access.
- Assuming a ruleset that blocks force-pushes also requires reviews. Check what it actually enforces.
