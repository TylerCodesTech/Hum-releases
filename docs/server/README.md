# Hum Server on TrueNAS

Hum Server is Hum in a browser. It runs in one container on your NAS, and you and your coworkers open it through your Cloudflare tunnel. Projects stay on the NAS.

This guide takes about an hour. It installs the app from [`compose.yaml`](compose.yaml), puts Cloudflare Access in front of it, and makes the first owner.

## What you need

- TrueNAS 24.10 or newer. Apps run on Docker from that version on, and **Install via YAML** is there. The steps below follow the TrueNAS 25.10 documentation; labels may differ a little on other versions.
- A Cloudflare tunnel that already works, and a domain on Cloudflare.
- The image `ghcr.io/tylercodestech/hum-server` set to public. That is a one-time step after the first release. See [Make the image public](#make-the-image-public-once).

Every value you must replace is written as `REPLACE-...`. Fill this in first and the rest is copying.

| In this guide | What it is | Yours |
| --- | --- | --- |
| TrueNAS version | Shown on the dashboard under **System Information** | |
| `REPLACE-POOL` | The pool that will hold Hum's datasets, such as `tank` | |
| `REPLACE-NAS-ADDRESS` | The NAS's address on your network, such as `192.168.1.10` | |
| `REPLACE-HUM-ADDRESS` | The address people will open, such as `hum.example.com` | |
| `REPLACE-TEAM-NAME` | Your Cloudflare Zero Trust team name (step 2) | |
| `REPLACE-AUD-TAG` | The Access application's audience tag (step 2) | |
| Where `cloudflared` runs | A TrueNAS app on this NAS, or another machine | |

## 1. Make three datasets

On **Datasets**, add `hum` in your pool, then `data` and `workspaces` inside it, then `hum-key` in the pool beside `hum`. Choose the **Apps** dataset preset for each. That preset lets the `apps` group (id 568) write to them. Hum runs as user and group 568, never as root.

| Dataset | Mounted in the container at | Holds |
| --- | --- | --- |
| `REPLACE-POOL/hum/data` | `/data` | Accounts, the encrypted secret store, settings, downloaded updates |
| `REPLACE-POOL/hum/workspaces` | `/workspaces` | Everyone's projects |
| `REPLACE-POOL/hum-key` | `/run/hum` | One small file, `master.key` |

Keep `hum-key` outside `hum`, as shown. Saved API keys, Git tokens and two-step sign-in secrets are encrypted in `data` with the key in `hum-key`. A snapshot or copy of `data` alone is then useless to anyone who gets hold of it. For the same reason, do not back the two up to the same place.

You can name the datasets differently. Then change the three `source:` lines in `compose.yaml` to match.

Leave **Exec** on for the `data` dataset (it is on by default). Updates are stored there and run from there.

## 2. Add a Cloudflare Access application

Do this before you add the tunnel route, so the address is never open to the internet without a sign-in.

1. In the Cloudflare dashboard, go to **Zero Trust → Access controls → Applications** and choose **Create new application**.
2. Choose **Self-hosted and private**, then **Add public hostname**. Enter the subdomain and pick the domain so that together they read `REPLACE-HUM-ADDRESS`.
3. Under **Access policies**, add a policy with the action **Allow** that includes your email address and each coworker's. Access refuses everyone who matches no Allow policy.
4. Set **Session Duration** to how often people should sign in to Cloudflare again, then choose **Create**.
5. Open the application again with **Edit**. Under **Additional settings**, copy the **Application Audience (AUD) Tag**. This is `REPLACE-AUD-TAG`.
6. Your team name is under **Zero Trust → Settings → Team name and domain**. It is the part before `.cloudflareaccess.com`. This is `REPLACE-TEAM-NAME`.

Hum checks Cloudflare's sign-in on every request once it has these two values. Anyone who reaches the NAS port without going through Cloudflare is refused. You do not need **Protect with Access** on the tunnel.

## 3. Install the app

1. Open [`compose.yaml`](compose.yaml) in a text editor and replace every `REPLACE-...` value. There are seven.
2. In TrueNAS, go to **Apps → Discover Apps**. Open the menu next to **Custom App** and choose **Install via YAML**.
3. For **Name**, type `hum`. Paste the file into **Custom Config** and choose **Save**.

What the file sets up:

- Hum runs as user 568 with a read-only system, no Linux capabilities and no way to gain any.
- It can write to the three datasets and to a small temporary folder in memory, and nowhere else.
- Port 30080 is opened on `REPLACE-NAS-ADDRESS` only. Pick another port if 30080 is taken.
- It may use up to 2 CPU cores and 2 GB of memory. Raise `cpus` and `memory` if several people will work at once.
- If a dataset path is wrong, the app fails to start and says so. It does not make a stray folder.

## 4. Read the log and back up the key

On **Apps → Installed**, select **hum**. In the **Workloads** box, open the container's logs. The first start prints two notices.

```
------------------------------------------------------------
Hum made a new master key:
  /run/hum/master.key
Back this file up somewhere safe. Saved keys, tokens and two-step sign-in
can't be read without it, and Hum won't start if it goes missing.
------------------------------------------------------------

------------------------------------------------------------
Hum Server setup code:  xxxx-xxxx-xxxx-xxxx
Open https://REPLACE-HUM-ADDRESS in a browser and type this code to make the first owner.
------------------------------------------------------------
```

Back up the key now. The file is `/mnt/REPLACE-POOL/hum-key/master.key` on the NAS. It is 32 random bytes, so a password manager may not take it as text. In **System → Shell**, this prints it as one line you can save:

```sh
sudo base64 /mnt/REPLACE-POOL/hum-key/master.key
```

To restore it, put that line in a file named `master.key` in the same dataset. Hum reads either form.

Keep the setup code for step 6. Hum makes a new code each time it starts until the first owner exists, so use the newest one in the log.

## 5. Add the address to your tunnel

The service address is the same wherever `cloudflared` runs: `http://REPLACE-NAS-ADDRESS:30080`.

If your tunnel is managed in the dashboard:

1. Go to **Networking → Tunnels** and select your tunnel.
2. On the **Routes** tab, choose **Add route**, then **Published application**.
3. Enter the subdomain and pick the domain so that together they read `REPLACE-HUM-ADDRESS`.
4. For **Service URL**, enter `http://REPLACE-NAS-ADDRESS:30080` and choose **Save**.

If your tunnel is set up in a `config.yml` file, add the hostname above the last rule, restart `cloudflared`, and point the name at the tunnel:

```yaml
ingress:
  - hostname: REPLACE-HUM-ADDRESS
    service: http://REPLACE-NAS-ADDRESS:30080
  - service: http_status:404
```

```sh
cloudflared tunnel route dns REPLACE-TUNNEL-NAME REPLACE-HUM-ADDRESS
```

**When `cloudflared` is a TrueNAS app on this NAS:** still use the NAS's address, not `localhost`. Inside the `cloudflared` container, `localhost` is that container, not the NAS.

**When `cloudflared` runs on another machine:** that machine must be able to reach `REPLACE-NAS-ADDRESS` on port 30080. Between the two machines the traffic is plain HTTP on your own network, so keep them on a network you trust.

## 6. Make the first owner

1. Open `https://REPLACE-HUM-ADDRESS`. Cloudflare asks you to sign in first.
2. Hum shows **Set up Hum**. Type the setup code from the log, your name, your email and a password, then choose **Continue**.

You are now the owner. Turn on two-step sign-in under your account, and keep the recovery codes it shows.

## 7. Invite coworkers

Each person needs two things.

1. Add their email address to the Access policy from step 2, so Cloudflare lets them through.
2. In Hum, open **People**, choose **Invite someone**, and send them the invite link. It is shown once and works for seven days.

When a person's Cloudflare email matches their Hum email, Hum offers **Continue as** that email, so they do not type a password twice. Owners can invite and remove people, end their sign-ins and read the **Activity** list. Members cannot.

## Where projects live

Inside the `workspaces` dataset:

- `people/<email>/<name>` is a person's own workspace.
- `shared/<name>` is a workspace everyone can open. Only owners make, rename or delete these.
- `.trash/` holds deleted workspaces for 30 days.

### Use a folder that is already on the NAS

To show an existing folder to everyone as a shared workspace, mount it under `/workspaces/shared`.

1. Make sure the `apps` group can write to the folder (edit the dataset's permissions and give group `apps` **Modify**).
2. Make the `shared` folder once, if it is not there yet. In **System → Shell**:

   ```sh
   sudo mkdir -p /mnt/REPLACE-POOL/hum/workspaces/shared
   sudo chown 568:568 /mnt/REPLACE-POOL/hum/workspaces/shared
   ```

3. On **Apps → Installed**, select **hum**, choose **Edit**, and add this to the end of the `volumes:` list. Keep the indentation the same as the entries above it.

   ```yaml
         - type: bind
           source: /mnt/REPLACE-POOL/REPLACE-FOLDER
           target: /workspaces/shared/REPLACE-NAME
           bind:
             create_host_path: false
   ```

4. Save. The folder appears under **Shared** as `REPLACE-NAME`.

Everyone who can sign in to Hum can read and change that folder, whatever its permissions say for them on the NAS.

## Updates

Hum Server updates itself. You do not need to pull a new image for each version.

- It looks for a new version on the Hum releases page, downloads it into the `data` dataset and checks its signature against the key built into the image.
- It then restarts into the new version. Everyone connected is reconnected in a few seconds.
- If the new version does not answer within a minute, Hum goes back to the version that was running and does not try that version again.
- If a downloaded version keeps stopping right after it starts, Hum goes back to the version built into the image.

Owners control this under **Settings → Updates**: **Update automatically** is on at first, and there are buttons to check and to update now.

The image only decides which version is built in. Pull a newer one when you like, by changing the tag in the app's YAML from `latest` to a version such as `2026.4.1.0`. Image tags are listed on the [package page](https://github.com/TylerCodesTech/Hum-releases/pkgs/container/hum-server).

### Go back to an earlier version by hand

1. In Hum, turn off **Settings → Updates → Update automatically**.
2. On **Apps → Installed**, stop **hum**.
3. Delete the folder `/mnt/REPLACE-POOL/hum/data/app/versions`. It holds only downloaded versions.
4. Choose **Edit** and set the image tag to the version you want, such as `ghcr.io/tylercodestech/hum-server:2026.4.0.1`. Skip this if the version built into your image is the one you want.
5. Start the app. The log says `Version ... is not on this server, so the version built into this image is run`.

If the log then says `This data was made by a newer Hum. Update Hum to open it`, the newer version changed how accounts are stored. Roll the `data` dataset back to the snapshot from before the update, or go forward again.

## Backup

- Add a **Periodic Snapshot Task** for `REPLACE-POOL/hum` with **Recursive** on. That covers `data` and `workspaces`. Daily is a good start.
- Send those snapshots off the NAS the way you do for your other datasets.
- Keep `master.key` somewhere else, as in step 4. A backup of `data` cannot be opened without it.

To restore: stop the app, roll back or restore the two datasets, make sure `master.key` is in `hum-key`, and start the app.

## Python runs and the host connection

Both are off. Hum says so when someone tries them. Turn one on by adding its line under `environment:` in the app's YAML.

```yaml
      HUM_ALLOW_PYTHON: "1"
      HUM_ALLOW_HOST: "1"
```

**Python runs.** A script runs inside the container as Hum itself. It can read and change every person's workspaces, the `data` dataset and the master key, and it can reach your network. Turn this on only if you trust every person you invite as much as you trust yourself.

**The host connection.** Hum Server opens SSH or Telnet connections from the NAS to the address a person enters. That lets people reach machines the NAS can reach, which may be more than their own computer can. Host passwords are kept in the server's secret store, not on each person's computer. Turn this on only if the NAS is allowed to talk to your Symitar host.

## Limits through Cloudflare

- **Uploads.** Cloudflare refuses a single request larger than 100 MB on the Free and Pro plans. Hum sends folder uploads in pieces of 8 MB, so large folders still work.
- **Slow answers.** Cloudflare gives up on a request when the server sends nothing for 125 seconds. Hum sends a little every 15 seconds while it works, so there is nothing to set.

## Troubleshooting

| What you see | What to do |
| --- | --- |
| TrueNAS cannot pull the image (`denied` or `unauthorized`) | The image is still private. See [Make the image public](#make-the-image-public-once). |
| The app will not start and names a path under `/mnt` | A dataset path in the YAML is wrong or the dataset does not exist. |
| `Hum Server can't start. Fix these settings first:` | The lines under it name each setting and what it should look like. |
| `Hum can't write to the data folder /data` | The `data` dataset does not let group `apps` (568) write. Check its permissions. |
| `The master key file at /run/hum/master.key could not be created` | The `hum-key` dataset is not mounted or does not let group `apps` write. |
| `The secret store at /data/secrets.vault needs its master key, and /run/hum/master.key is missing` | Put your backup of `master.key` back in `hum-key`. Do not let Hum make a new key: it cannot open the old store. |
| The browser says `Open Hum through its Cloudflare address.` | You opened the NAS address directly, or the hostname is not covered by the Access application, or the AUD tag is from another application. |
| The log says `Nobody can get in through Cloudflare Access right now.` | Hum cannot fetch Cloudflare's keys. Check the team name, and that the NAS can reach the internet. |
| Signing in fails with `This request didn't come from Hum's own page, so it was refused` | `HUM_PUBLIC_URL` in the YAML is not the address you opened. It must be `https://REPLACE-HUM-ADDRESS` exactly. |
| Cloudflare shows a 502 page | The route's **Service URL** is wrong, or `cloudflared` cannot reach the NAS on port 30080. |
| You need the setup code again | Open the log. Hum prints a new code at each start until the first owner exists. |
| Settings says this copy cannot update itself | The line under it gives the reason. A new version then arrives only when you change the image tag. |

### An owner is locked out

If an owner forgets their password or loses their two-step device, open a shell in the container (**Apps → Installed → hum → Workloads**, the shell button) and run:

```sh
/opt/hum/hum-server recover REPLACE-OWNER-EMAIL
```

It prints a temporary password, turns off that owner's two-step sign-in and ends their sign-ins:

```
------------------------------------------------------------
Their Name (owner@example.com) can sign in again.
Temporary password:  ...
------------------------------------------------------------
```

If it says `This data was made by a newer Hum`, the server has updated itself since the image was made. Run the newest copy instead. `ls /data/app/versions` lists them:

```sh
/data/app/versions/REPLACE-VERSION/hum-server recover REPLACE-OWNER-EMAIL
```

## Make the image public (once)

GitHub may keep a new package private. After the first release that builds Hum Server:

1. On GitHub, open your profile or organization, choose the **Packages** tab and open **hum-server**.
2. If it says **Private**, choose **Package settings**. Under **Danger Zone**, choose **Change visibility**, select **Public**, type the package name and confirm. A public package cannot be made private again.
3. The package page should show `Hum-releases` as its repository. The image carries a label that links it. If it is not linked, choose **Connect repository** on the package page and pick `Hum-releases`.
4. If the package belongs to an organization and **Public** is not offered, an organization owner must allow public packages first: **Settings → Packages → Package Creation → Public**.

Anyone can then pull the image without signing in. The source code stays private.

## Sources

Checked on 20 December 2026.

- TrueNAS, [Installing Custom Apps](https://apps.truenas.com/managing-apps/installing-custom-apps/)
- TrueNAS 25.10, [Install Custom App Screens](https://www.truenas.com/docs/scale/25.10/scaleuireference/apps/installcustomappscreens/)
- TrueNAS, [Adding and Managing Datasets](https://www.truenas.com/docs/scale/datasets/managingdatasets/)
- Cloudflare, [Add routes](https://developers.cloudflare.com/cloudflare-one/networks/routes/add-routes/)
- Cloudflare, [Set up Cloudflare Tunnel](https://developers.cloudflare.com/tunnel/get-started/)
- Cloudflare, [Publish a self-hosted application to the Internet](https://developers.cloudflare.com/cloudflare-one/access-controls/applications/http-apps/self-hosted-public-app/)
- Cloudflare, [Validate JWTs](https://developers.cloudflare.com/cloudflare-one/access-controls/applications/http-apps/authorization-cookie/validating-json/) (where the AUD tag is)
- Cloudflare, [Getting started FAQ](https://developers.cloudflare.com/cloudflare-one/faq/getting-started-faq/) (where the team name is)
- Cloudflare, [Connection limits](https://developers.cloudflare.com/fundamentals/reference/connection-limits/) (Proxy Read Timeout, 125 seconds)
- Cloudflare, [Error 413](https://developers.cloudflare.com/support/troubleshooting/http-status-codes/4xx-client-error/error-413/) (upload size by plan)
- GitHub, [Configuring a package's access control and visibility](https://docs.github.com/en/packages/learn-github-packages/configuring-a-packages-access-control-and-visibility)
- GitHub, [Connecting a repository to a package](https://docs.github.com/en/packages/learn-github-packages/connecting-a-repository-to-a-package)
- GitHub, [Publishing and installing a package with GitHub Actions](https://docs.github.com/en/packages/managing-github-packages-using-github-actions-workflows/publishing-and-installing-a-package-with-github-actions)
