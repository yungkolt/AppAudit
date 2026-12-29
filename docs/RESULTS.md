# Test results

Run on December 28, 2026, in a personal test tenant with 17 app registrations. Ten of them were fake apps created by the scripts in `test-tenant`. The [expected findings](EXPECTED.md) were written before any of the checks.

## What it caught

| Fake app | Expected | Found |
| --- | --- | --- |
| 01 Healthy | Nothing | Nothing |
| 02 Expired secret | Credentials | Credentials |
| 03 Secret expires in 10 days | Credentials | Credentials |
| 04 One expired and one valid secret | Credentials | Credentials |
| 05 Mail.Read requested, not granted | Nothing | Nothing |
| 06 No owner | Owners | Owners |
| 07 Only a disabled owner | Owners | Owners |
| 08 One active and one disabled owner | Nothing | Nothing |
| 09 Mail.Read granted | Permissions | Permissions |
| 10 No owner, expired secret, Mail.Read granted | All three | All three |

All 9 expected findings were reported, with no extra findings on the fake apps. App 10 ranked first with 6 points.

## A mistake it found that wasn't planned

The separate app used to create the fake apps scored 5. It was meant to have only the delegated version of `Application.ReadWrite.All`, but the application version had been granted too. That version works with no user signed in, so anyone who added a secret to the app could have changed every app in the tenant.

The fix was to revoke the admin consent first and then remove the permission. Removing a permission doesn't take back access that was already granted. On the next run, the app dropped to 2 points, for having no owner.

## What it missed

- The same app also has the delegated permission `AppRoleAssignment.ReadWrite.All`, which is very powerful. The report didn't mention it, because the tool doesn't check delegated permissions.

## What it could get wrong

- App 04 is flagged even though it still has a working secret. The expired one should be cleaned up, but it isn't urgent.
- An app with one high-risk permission gets the same score as an app with five.

## What didn't go as expected while building the test

- Entra rejected a secret with a start date 30 days in the past. The fake apps use secrets that expire after five minutes instead.
- The person who created an app wasn't added as its owner in this tenant, so the script adds owners itself.
