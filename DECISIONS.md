# Decisions

## Sign in as a user, not as an app
Why: There is no secret to store, leak or rotate.
Downside: Someone has to sign in, so it can't run on a schedule.

## Request only Application.Read.All
Why it's needed: It's the least privileged permission that can list every app registration, along with its credentials, owners and granted permissions.
What someone could do with it: See which apps have powerful access, no owner or old secrets. That's a map of which apps are worth attacking.
What they couldn't do: Change or delete anything, read email or files, or see secret values.

## Request User.Read.All as well
Why it's needed: To see whether an app's owner is a disabled account.
What goes wrong without it: Graph still lists the owner but leaves most details blank, so an app with only a disabled owner would look fine.

## Use a separate app to create the fake apps
Why: Creating and deleting apps needs write access. Keeping that in a separate app means the auditor never has permission to change anything.
Downside: It's a second, more powerful app to look after, so it only exists in my test tenant.

## Keep the checks separate from Graph
Why: One part collects the data and the checks only look at the results. I can test the checks with fake apps, offline, and if a result is wrong I know which part to look at.

## Score by adding points
How: Each failed check adds points once: 3 for a high-risk permission, 2 for no active owner, 1 for a bad credential.
Why this order: A high-risk permission can affect the whole company. With no owner, nobody notices or fixes problems. An expired secret usually affects only one app.
When it could mislead: An app with one high-risk permission gets the same score as an app with five.

## Known gaps
- Delegated permissions are not checked.
- Only apps registered in this tenant are checked, not outside apps that someone approved.
- Only Microsoft Graph permissions are checked, not ones granted directly on Exchange or SharePoint.
- Only the 14 permissions in HighRiskPermissions.csv count as high risk.
