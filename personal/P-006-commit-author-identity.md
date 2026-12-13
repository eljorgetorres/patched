---
id: P-006
title: Check who your commits are credited to
category: code-hosting
area: personal
---

# P-006: Check who your commits are credited to

**Category:** code-hosting

## The risk

A code host links each commit to an account by its email address. If a commit uses an address that isn't tied to you, the host can credit someone else as the author.

## What happened

A commit was made with a generic no-reply address instead of the account's own no-reply address. The code host matched that generic address to a random account, and showed that stranger as the author of the commit.

## What I did

- Set the rule that every commit is authored with the account's own no-reply address, the one that includes the account ID.
- Checked both the author and the committer on each new commit before pushing.

## How to verify

```sh
git log --format='%h %an <%ae> | %cn <%ce>'
```

Every line should show your name and your own no-reply address. On the code host, the commit should show your profile as the author.

## Common mistakes

- Letting a tool or script commit with its default identity.
- Using a generic no-reply address because it "hides" your email. Your account's own no-reply address hides it too, and still credits you.
- Checking only the author and not the committer.
- Noticing only after pushing.
