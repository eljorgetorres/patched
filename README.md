# patched

Notes on security problems I found and fixed on small side-project sites.

I build and help with small sites on Vercel, Supabase, and Next.js. Now and then I check them for leaks and bad defaults. When something gets fixed and I've confirmed the fix, I write it up here: what I found, why it mattered, what I changed, and how you can check your own project.

I only write up things that are already fixed. I describe the kind of mistake, not the target, so there are no site names, no values, and nothing you could replay against someone else's site.

## Write-ups

| ID | Title | Severity | Category |
|---|---|---|---|
| [F-001](findings/F-001-privileged-keys-on-preview.md) | Privileged keys were also available to preview deployments | Medium | secrets-scoping |
| [F-002](findings/F-002-public-bucket-listing-and-limits.md) | A public storage bucket could be listed, and table security didn't cover it | Medium | storage-access |
| [F-003](findings/F-003-in-memory-rate-limit-on-serverless.md) | A rate limit kept in memory didn't limit anything on serverless | Medium | rate-limiting |

Each write-up has the same parts: what happened, why it matters, root cause, the fix, how to check your own project, and references.

## Skills

Small, read-only skills for AI coding agents. They run the same kind of check on a site you own. Copy or adapt them.

- [live-site-leak-probe](skills/live-site-leak-probe/SKILL.md): look at a live site for exposed files, keys, and weak headers
- [hosting-env-headers-audit](skills/hosting-env-headers-audit/SKILL.md): check environment scoping, preview protection, and headers
- [supabase-rls-storage-audit](skills/supabase-rls-storage-audit/SKILL.md): check row security, grants, and storage buckets
- [contact-form-hardening](skills/contact-form-hardening/SKILL.md): review a public form that sends mail
- [fix-verify-ship-loop](skills/fix-verify-ship-loop/SKILL.md): ship approved fixes and verify each one

## What this isn't

- Not a formal penetration test.
- Not a disclosure about any named product or site.
- Not exploit code or reproduction steps.
- Not permission to scan systems you don't own.

## License

MIT. See [LICENSE](LICENSE).
