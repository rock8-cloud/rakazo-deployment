# Updating a copy of this template

These are instructions for the agent that updates a copy of `rock8-cloud/rakazo-deployment` to a newer
template version. The copy is the repository you are working in. Its current version is in
`.rock8cloud/blueprint.json`. The target version is in your task.

1. Fetch the template: `git fetch https://github.com/rock8-cloud/rakazo-deployment.git main`.
2. For the current version and the target version, find the last template commit whose
   `.rock8cloud/blueprint.json` has that version. These are the base and the target.
3. Apply the template's changes between base and target to the copy. Keep every change the owner
   made. Touch only files the template changed.
4. When the owner changed the same lines as the template, keep the template's change for the
   `FROM` line in `Dockerfile` and for everything under `vendor/`, and merge by hand everywhere
   else. Never leave conflict markers.
5. Set `version` in `.rock8cloud/blueprint.json` to the target version.
6. Read the Rakazo release notes from the current version to the target version at
   https://github.com/elie222/rakazo/releases. Note new required environment variables, removed
   settings and anything the release notes say to do by hand.
7. Open one pull request titled `Update Rakazo to <target version>`. Do not merge it. In its body,
   list the changed files, every conflict and how you resolved it, and the notes from step 6.
   Remind the owner to back up the database and `ENCRYPTION_KEY` before merging.

Never commit secrets. Environment variables live in the Rock8Cloud service settings, not in the
repository. Write the needed changes in the pull request body instead.
