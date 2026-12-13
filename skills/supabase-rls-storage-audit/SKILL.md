---
name: supabase-rls-storage-audit
description: Read-only audit of Supabase (or similar) RLS, grants, default privileges, Auth settings, and storage bucket policies. Use when checking for open tables, listable public buckets, or privilege drift. Never retrieve or print key values.
---

# Database, RLS, and storage audit

## Hard rules

- Read-only SQL and advisor checks. No row payloads unless a count or existence flag is required to prove a finding, and never dump object names that would reveal a private file.
- Do not retrieve publishable, anonymous, or service-role key material. If a tool would return a key, do not call it.
- Do not apply migrations, change policies, or touch Auth settings without the owner's yes.

## What to check

- Security advisors first (and performance if you have time). Record WARN and ERROR; treat INFO as notes.
- Every table in `public`: RLS on or off, policies, and grants to `anon`, `authenticated`, and `PUBLIC`.
- "RLS enabled, no policy" plus no client grants is usually **intentional deny-all**, not a hole. Do not add a public write policy to clear the lint.
- Default privileges for every role that creates objects, not only `postgres`. A tight revoke on one role can leave a platform-owned role still auto-granting new tables to client roles.
- Extensions installed in `public`. Moving one is a real migration if columns already use its types — flag it, do not apply it mid-audit.
- Storage buckets: public vs private, list vs get, MIME and size caps, and whether files that should not be public live in a public bucket. Table RLS does not automatically cover storage.
- Auth: leaked-password protection, whether signup is open, and whether every privileged user has MFA. These are often dashboard toggles.
- Functions: prefer no public EXECUTE on application functions. Extension helpers in `public` are a reason to move the extension.

## How to recommend a change

- Production SQL, storage policy, and Auth toggles need the owner's yes.
- Verify after an approved storage change that a known public object still returns 200, without listing the bucket or naming private objects.
- If you revoke default privileges, re-read the catalog and report any residual grants under other roles.
