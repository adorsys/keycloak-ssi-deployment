# Keycloak OpenID4VCI Helm Chart

This chart runs the official Keycloak image with OpenID4VCI enabled and loads
the OID4VP and Token Status List providers at pod startup. Use Terraform to
configure realms, clients, and credentials after Keycloak is ready.

---

## Prerequisites

- Helm v3 and access to the EKS cluster.
- The `datev-secret-store` SecretStore in `datev-wallet`, with access to
  `datev-wallet-secrets`. The chart's ExternalSecret syncs `DB_PASSWORD`
  and `KC_BOOTSTRAP_ADMIN_PASSWORD` into the `keycloak-secret` Kubernetes Secret.
- The `eudi-adorsys-tls` TLS Secret in `datev-wallet` and an ingress controller.
  Ingress terminates public TLS and connects to Keycloak over HTTPS. Keycloak
  reads the certificate and key from the mounted Secret. The ingress controller
  does not verify the backend certificate by default; configure backend
  certificate verification separately if it is required.
- The `high-performance` StorageClass for the bundled PostgreSQL instance.
- A new PostgreSQL claim named `data-keycloak-ssi-postgres-0` is created for
  this deployment; it does not reuse the older `data-keycloak-postgres-0` claim.
- The `keycloak-issuer-keystore` Secret, containing the EUDI Hub sandbox
  PKCS#12 file as `oid4vc-ecdsa-only.eudi-hub-sandbox.p12`.
- The `keycloak-pid-status-list-ca` Secret, containing the sandbox PID
  Status List signer CA as `pid-status-list-ca.pem`.
- Access to Quay and Docker Hub for the container images, and HTTPS egress
  from the pod to the GitHub API and release asset hosts for the provider JARs.

---

## Chart Contents

| File / Directory                   | Description                                                                             |
| ---------------------------------- | --------------------------------------------------------------------------------------- |
| `Chart.yaml` / `Chart.lock`        | Chart metadata and dependency lock                                                      |
| `values.yaml`                      | Default configuration values, including image, database, TLS, and environment variables |
| `templates/external-secrets.yml`   | Syncs the database and bootstrap admin passwords through External Secrets              |
| `local_test_minikube/`             | Example SecretStore for Minikube                                                       |

---

## EKS deployment

Deploy one `keycloak` Helm release in the `datev-wallet` namespace, with
`keycloak.eudi-adorsys.com` as its public hostname. Configure each component
in its own realm within that instance.

Before installing, review the database, TLS, and secrets settings in
`values.yaml`. Set `app-template.global.hostname` for the public Keycloak and
ingress hostname, and `app-template.global.oid4vpManagedRealms` to the
comma-separated list of realms managed by the OID4VP authenticator. The TLS
certificate must cover the chosen hostname. The provider init container downloads pinned release JARs
into a pod volume, checks their SHA-256 hashes, and makes them available in
`/opt/keycloak/providers`. Set the Keycloak image and provider release
versions under `app-template.global.versions` at the top of `values.yaml`.
When changing the Keycloak version, also update `appVersion` in `Chart.yaml`
to keep the chart metadata accurate. The installer selects the matching JAR
from each release and checks its SHA-256 digest against the release metadata.

Helm renders charts on the deploying machine, while containers run on EKS
nodes. A local path to `providers/` therefore cannot be mounted directly in
the pod. The init container fetches the release files over HTTPS. GitHub API
rate limits apply to unauthenticated requests.

### Issuer keystore

Create the dedicated Secret from the PKCS#12 file on the deployment machine:

```bash
kubectl -n datev-wallet create secret generic keycloak-issuer-keystore \
  --from-file=oid4vc-ecdsa-only.eudi-hub-sandbox.p12='<path-to-keystore>/oid4vc-ecdsa-only.eudi-hub-sandbox.p12' \
  --dry-run=client -o yaml | kubectl apply -f -
```

Create the PID Status List trust anchor Secret from the sandbox CA PEM:

```bash
kubectl -n datev-wallet create secret generic keycloak-pid-status-list-ca \
  --from-file=pid-status-list-ca.pem='<path-to-ca>/pid-status-list-signer-ca-2026.pem' \
  --dry-run=client -o yaml | kubectl apply -f -
```

The chart loads this certificate through `KC_TRUSTSTORE_PATHS`. This extends
Keycloak's global truststore, while status checking and presentation during
issuance remain controlled by each realm's Terraform settings.

Install or upgrade the chart after creating the Secret:

```bash
helm dependency build ./infrastructure/keycloak-chart
helm upgrade --install keycloak ./infrastructure/keycloak-chart -n datev-wallet --wait
```

The chart mounts the same Secret entry into a separate directory under
`/opt/keycloak/data/keystores` for the three configured realms:
`oid4vc-vci`, `oid4vci-demo-env`, and `oid4vc-pos`.
The value of `app-template.global.issuerKeystoreKey` is used as the Secret key
and as the filename in each realm directory.
Keycloak uses this directory as its Java keystore root. For example, set the
`oid4vci-demo-env` Terraform variable `oid4vc_keystore_path` to:

```text
/opt/keycloak/data/keystores/oid4vci-demo-env/oid4vc-ecdsa-only.eudi-hub-sandbox.p12
```

Set the other realm paths to their own directory under the same root before
applying their Terraform configuration to this instance. The keystore password
remains a separate Terraform secret value. See the [Terraform guide](../terraform/README.md).

Kubernetes updates mounted Secret files eventually. Restart Keycloak after
rotating a keystore so the key provider reloads the new material.

## Local / Minikube testing

The `local_test_minikube` directory contains an example SecretStore.
Adapt the hostname, TLS Secret, and StorageClass for your local cluster.
