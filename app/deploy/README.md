# Deploy the web game at `/golf/`

The game does not need Node.js in production. It is a static site, and its
relative module and stylesheet URLs work when it is served at
`https://lukesplace.online/golf/`.

These instructions assume the domain already points at the VPS and the
existing HTTPS virtual host for `lukesplace.online` is working. Keep the
current TLS/certificate configuration; add only the relevant location below.

## 1. Upload a release

From the repository on your own computer, create the destination and upload
only the files used by the browser. Replace `USER@VPS` with the SSH login and
host for the server:

```sh
ssh USER@VPS 'sudo install -d -m 0755 /var/www/thegolfernext/app && sudo chown "$USER":"$USER" /var/www/thegolfernext/app'

rsync -av \
  app/index.html \
  app/style.css \
  app/app.mjs \
  app/data.mjs \
  app/engine.mjs \
  USER@VPS:/var/www/thegolfernext/app/
```

If the repository is cloned directly on the VPS instead, copy the same five
files into `/var/www/thegolfernext/app/` with `install -m 0644`.

## 2A. Nginx

Copy the contents of [`nginx-golf.conf`](nginx-golf.conf) into the existing
HTTPS `server` block for `lukesplace.online`. The resulting virtual host will
contain both its existing settings and the two `/golf` locations.

On Debian or Ubuntu, check and reload the configuration with:

```sh
sudo nginx -t
sudo systemctl reload nginx
```

The trailing slash on both the URL location and `alias` matters. Do not use a
`root` directive in its place: that would look for files in an extra `golf`
directory.

## 2B. Apache

Use this section instead of the Nginx section. Copy the contents of
[`apache-golf.conf`](apache-golf.conf) into the existing HTTPS
`<VirtualHost *:443>` for `lukesplace.online`.

On Debian or Ubuntu, check and reload the configuration with:

```sh
sudo apache2ctl configtest
sudo systemctl reload apache2
```

On RHEL-family systems the service is normally named `httpd`, and the config
test command is `sudo apachectl configtest`.

## 3. Verify the deployment

Run these checks from any machine with network access to the site:

```sh
curl -I https://lukesplace.online/golf
curl -I https://lukesplace.online/golf/
curl -I https://lukesplace.online/golf/app.mjs
```

The first request should redirect to `/golf/`. The other two should return
`200`; `app.mjs` should have a JavaScript content type. Then open
`https://lukesplace.online/golf/` and start a round. Scores stay in that
browser's local storage, so this deployment does not require a database or a
writable server directory.

## Updating the game

Run the same `rsync` command after each change. The supplied web-server rules
tell browsers to revalidate files, so a normal refresh will pick up the new
release.

If the VPS firewall is not already configured for the main site, allow TCP
ports 80 and 443 using the firewall tooling already in use on that server.
