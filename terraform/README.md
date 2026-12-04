# Terraform

Root modules for things Flux can't reach, run with OpenTofu. CI plans on PRs (in the job summary) and applies on `main`.

## azure

Everything in my Pay-As-You-Go subscription, imported as it was built in the portal. Portal dashboards, Network Watchers and App Insights smart detection rules are left out, since Azure makes those on its own.

* `import` blocks adopt everything, so state is just a cache. Deleting a resource's block deletes it, except `vm-shared` and its disk (`prevent_destroy`).
* CI signs in as the `id-homelab-terraform` managed identity with GitHub OIDC, so there's no secret. It's federated to this repo's PRs and `main`, with Contributor on the subscription.
* The function apps use `azapi`, because azurerm prints their app settings (and secrets) in plans. App settings stay in the portal.

## cloudflare

My two zones and the Zero Trust account, imported as they were built in the dashboard: DNS, rulesets, Access, WARP profiles, the tunnel route, Pages, R2, and API tokens.

* Controllers own the rest, so they're left out. [cloudflare-kubernetes-gateway](https://github.com/pl4nty/cloudflare-kubernetes-gateway) owns the `cluster-1` tunnel and its `cfargotunnel.com` CNAMEs, and external-dns owns the records next to its TXT records. Workers, KV and `uptimeflare` deploy with wrangler from their own repos. pl4nty/winget-extras sets its `x-ms-meta-sourceversion` header on publish, so that value is ignored.
* `import` blocks adopt everything, so state is just a cache here too.
* API token and service token values are never readable, so importing them only manages permissions and expiry. Bumping a service token's `client_secret_version` rotates it.
* Access policies are per-app, so apps only reference them by ID.
* CI uses the `pl4nty/homelab` API token, the `CLOUDFLARE_API_TOKEN` secret. Cloudflare has no OIDC, so it's rotated by hand.

## github

Settings for every repo in my account, found by search: features, merge options, secret scanning, Dependabot alerts, and Actions permissions. Defaults and per-repo overrides are in `repos.tf`. Descriptions, homepages and topics stay in the GitHub UI.

* `import` blocks adopt every repo on each run, so state is just an Actions cache and losing it is harmless.
* A repo that drops out of search is forgotten (`lifecycle { destroy = false }`), never deleted or archived.
* Archived repos are read-only, so they're tracked but not changed. Archive a repo with an `archived = true` override.
* The `secrets` output lists every repo's Actions secret names. GitHub never returns values, so they're set in the UI.

## grafana

My Grafana Cloud stack: integrations, and the dashboards I made or imported by hand.

* Integrations install their own dashboards and alert rules, so those are left out. Changing an integration reinstalls it, since Grafana has no in-place upgrade.
* `import` blocks adopt the dashboards, so state is just a cache here too. Dashboards live in `dashboards/` as JSON, so export from the UI and paste over the file to keep edits.
* Grafana-managed rules (the integrations') go to the default contact point. It reuses the Cloud Alertmanager's email address, which the Mimir rules already send to, so the address stays out of git.
* CI uses an Admin service account token, the `TERRAFORM_GRAFANA_TOKEN` secret.

## oracle

The Always Free A1 VM `talos-oci-a1` (`talos/node/talos-oci-a1`): its VCN, firewall, IPv6, and the instance principals the OCI cloud controller and CSI use.

* `import` blocks adopt everything that already exists, so state is just a cache here too. The VCN, subnet and VM can't be destroyed (`prevent_destroy`).
* The VM ignores every change, since nearly any field replaces it and Talos owns it after boot. To make a new one, run `talos/oracle-image.sh` first, then add its `public_ip` output to `talos/topf.yaml` and `talos/node/talos-oci-a1/certsans.yaml`.
* OCI allocates the VCN's IPv6 /56 on apply, so a VCN getting IPv6 needs a second apply for the subnet and VM addresses. Talos reads them at boot, so reboot the node after.
* CI uses an API key, whose private key is the `OCI_PRIVATE_KEY` secret.
