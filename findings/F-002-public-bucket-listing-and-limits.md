---
id: F-002
title: A public storage bucket could be listed, and table security didn't cover it
severity: Medium
category: storage-access
stack: Supabase
fixed_on: 2026-11-20
verified_on: 2026-11-20
sources: Supabase storage access control docs; OWASP File Upload cheat sheet
---

# F-002: A public storage bucket could be listed, and table security didn't cover it

**Severity:** Medium · **Category:** storage-access · **Stack:** Supabase
**Fixed:** 2026-11-20 · **Verified:** 2026-11-20, by checking that a file meant to be public still loaded and that the broad list access was gone

## What happened

A site I help with keeps its images in a public storage bucket. The tables behind the site had row security that decided what visitors could see. I had assumed that rule also covered the images.

It didn't. Storage has its own policies, separate from table row security. The bucket's policy let anyone list everything in it, and the policy had no check tying a file to anything in the tables. The bucket also had no limits on file size or file type for uploads.

## Why it matters

Listing turns "you need to know the exact URL" into "you can browse the whole bucket". Anything stored there, whether or not the site links to it, becomes easy to find. No limits on size or type means the bucket can fill up with huge or unexpected files. Uploads were already restricted to signed-in users, so the limits were mostly defense in depth.

## Root cause

I assumed table row security protected the files too. That assumption is wrong in Supabase. Row security governs tables. Storage objects are governed by policies on the storage schema, and a public bucket serves its objects to anyone who has the URL.

## The fix

- I dropped the broad list policy so visitors can't enumerate the bucket. Files the site links to still load by URL.
- I set a maximum file size on the bucket and limited it to common web image types.
- I confirmed that a file meant to be public still loads with the same content type. I didn't list the bucket to prove listing was blocked.

## Check your own project

1. List your buckets and mark each as public or private.
2. For each public bucket, read its storage policies. Look for a select policy with no condition.
3. Ask what is in each public bucket. Assume anyone with a URL can read it.
4. Check each bucket for a size limit and an allowed-types list.
5. After a change, load one file that should be public and confirm it still works.

## Residual risk / what this doesn't cover

A public bucket is readable by URL, whatever the list policy says. If a file shouldn't be available to everyone, don't put it in a public bucket. Use a private bucket and serve it with short-lived signed URLs. Size and type limits help, but they don't replace checking uploads on the server.

## References

- Supabase, Storage access control: https://supabase.com/docs/guides/storage/security/access-control
- Supabase, Row Level Security: https://supabase.com/docs/guides/database/postgres/row-level-security
- OWASP, File Upload Cheat Sheet: https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html
