# Rakazo on Rock8Cloud

A thin wrapper that runs [Rakazo](https://github.com/elie222/rakazo) on Rock8Cloud in one
container, with Postgres and S3 storage from Rock8Cloud.

- `Dockerfile` starts from the published Rakazo image of one release and never runs as root.
- `rock8cloud/start.sh` sets the addresses and storage, migrates the database, creates the owner
  account and runs the API, worker and web in one container.
- `.rock8cloud/blueprint.json` names the template version. Rock8Cloud compares it with this
  repository to offer updates.

## Sign in

Open the app and sign in with `OWNER_EMAIL` and `OWNER_PASSWORD` from the service variables.
Signups are closed. Connect your models inside Rakazo after you sign in.

## Updates

When this template moves to a newer Rakazo release, Rock8Cloud shows an update on your service.
The update opens a pull request in your copy. Back up the database and `ENCRYPTION_KEY` before you
merge it.

## Moving this template to a new Rakazo release

Change the `FROM` tag in `Dockerfile` and `version` in `.rock8cloud/blueprint.json` together.
`rock8cloud/start.sh` stands in for the single-container start script in Rakazo's `infra/` folder,
so compare that script between the two releases and carry its changes over.
