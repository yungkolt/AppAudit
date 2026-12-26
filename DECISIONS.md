# Decisions

## Sign in as a user, not as an app
Why: No secrets to store, leak or rotate
Downside: Needs someone to sign in, can't run on schedule

## Request only Application.Read.All
Why it's needed: The tool only gets what your account and app's permissions allow. Even if a Global Administrator signs in, the tool can only read applications, because Application.Read.All is all the app was granted.
What someone could do with it: Read every app registration and service principal. See granted permissions and when secrets expire. That's a map of which apps are worth attacking.
What they couldn't do: Change or delete anything
