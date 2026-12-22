# SystemLink Enterprise 2026-12 Release Notes

The 2026-12 release for SystemLink Enterprise has been published to
<https://downloads.artifacts.ni.com>. This update includes new features, bug
fixes, and security updates. Work with your account representative to obtain
credentials to access these artifacts. If you are not upgrading from the
previous release, refer to past release notes to ensure you have addressed all
required configuration changes.

## New Features and Behavior changes

Explore the December 2026 SystemLink release.

- Review connection information, including the SystemLink web server URL, API
  URL, MCP server URL, and MCP server access status. View this information under
  Account settings through the Connections tab.
- Support for skills in the SystemLink MCP server. Skills allow AI assistants to
  perform more complex tasks, such as finding a common available time slot for
  multiple systems. For more information, refer to
  [Connecting AI Assistants to the SystemLink MCP Server](https://www.ni.com/docs/en-US/bundle/systemlink/page/connect-mcp-server.html).

## Helm Chart Breaking Changes

No breaking changes were introduced in this release.

## Upgrade Considerations

### RabbitMQ Version

SystemLink Enterprise includes a deployment of the
[RabbitMQ](https://www.rabbitmq.com/) message bus. Because you cannot skip minor
versions when updating RabbitMQ, you may not be able to upgrade directly between
versions of SystemLink Enterprise.

The following table displays the version of the RabbitMQ dependency for each
released version of SystemLink Enterprise. For more detailed update
instructions, refer to
[Updating SystemLink Enterprise](https://www.ni.com/docs/en-US/bundle/systemlink-enterprise/page/updating-systemlink-enterprise.html).

| RabbitMQ Version | First SystemLink Enterprise Version | Last SystemLink Enterprise Version |
| ---------------- | ----------------------------------- | ---------------------------------- |
| 3.11.x           | 0.12.x                              | 0.15.x                             |
| 3.12.x           | 0.16.x                              | 0.24.x                             |
| 3.13.x           | 0.25.x                              | 0.29.56                            |
| 4.0.x            | 0.30.74                             | 0.36.63                            |
| 4.1.x            | 0.37.84                             | 0.43.92                            |
| 4.2.x            | 0.44.55                             | current                            |

## Bugs Fixed

[SystemLink Enterprise 2026-12 Closed Bugs](https://github.com/ni/install-systemlink-enterprise/tree/2026-12/release-notes/2026-12/closed-bugs-sle-2026-12.xlsx)

## Software Bill of Materials and Notices

[SBOM](https://github.com/ni/install-systemlink-enterprise/tree/2026-12/release-notes/2026-12/sbom)

[Notices](https://github.com/ni/install-systemlink-enterprise/tree/2026-12/release-notes/2026-12/notices)

## Versions

**Top Level Helm Chart:** `systemlink 0.56.98`

**Admin Helm Chart:** `systemlink-admin 0.56.19`

**Elasticsearch Helm Chart:** `systemlinkelasticsearch 0.18.16`

### NI Containers

```text
aiassistantservice:0.6.62
alarmservice-routine-executor:0.31.31
alarmservice:0.31.31
alarmsui:0.41.48
assetservice:0.42.41
assetservicecdc:0.10.18
assetui:0.41.83
comments:0.40.37
dashboardsui:0.44.46
dataframeservice-nessie:1.36.35
dataframeservice:1.36.35
dynamicformfields:0.25.35
executionsui:0.44.47
feedservice:0.33.34
feedsui:0.32.43
fileingestioncdc:0.17.19
filesui:0.45.54
grafana-auth-proxy:0.42.28
grafana-plugins:5.25.1
grafana-rbac-integrator:0.42.53
helium-dataservices-mongomigration:0.43.16
helium-dataservices:0.43.16
helium-fileingestionservices:1.35.15
helium-salt-master:1.41.15
helium-serviceregistry:0.51.18
helium-taghistoriandataretention:0.39.18
helium-taghistorianmongomigration:0.39.18
helium-taghistorianservices:0.39.18
helium-userservices:0.51.27
helium-webappservices:0.49.22
helium-webserver:0.58.44
jupyter-notebook-userpod:2.34.23
jupyterui:0.44.41
labmanagementui:0.35.76
landingpageui:0.44.45
locationmanagementui:0.14.58
locationservice:0.15.38
nbexec-execution-helpers:0.44.132
nbexec-notebook-runner:0.44.142
nbexecservice:0.45.85
nbparsingservice:0.44.14
ni-grafana:v12.3.1-43671214e26-ni
notification:0.44.33
rabbitmq:0.3.0
repository:0.40.42
routineeventtrigger:0.45.27
routineexecutor:0.45.31
routinescheduletrigger:0.45.29
routineservice-v2:0.46.29
routineservice:0.46.29
routinesui:0.45.79
securityui:0.44.59
session-manager-service:0.52.29
sl-configurable-http-proxy:2.34.17
sl-k8s-hub:2.34.24
smtp:0.44.31
specificationmanagement:0.35.35
swaggerapi:0.39.9
systemscdc:0.8.18
systemsmanagementservice:0.44.62
systemsstateservice:0.34.34
systemsstatesui:0.33.39
systemsui:0.45.125
tageventprocessor:0.43.16
tagsui:0.40.54
tdmreader:0.5.29
testinsightsui:0.44.98
testmonitorservice:0.53.38
userdata:0.44.33
userservice-setup:0.52.3
webapphostui:0.43.50
workitem:0.12.36
```

### 3rd Party Containers

```text
alpine/curl:8.23.0
alpine:3.25.0
apache/flink-kubernetes-operator:1.16.1@sha256:ccdd39d45fc4ffa97de08075302973aa2016bc2f4c9e65ad0b764a12555a4dfe
bitnami-secure/containers/debian-12/argo-workflow-cli:4.1.7-debian-12-r0
bitnami-secure/containers/debian-12/argo-workflow-controller:4.1.7-debian-12-r0
bitnami-secure/containers/debian-12/argo-workflow-exec:4.1.7-debian-12-r3
bitnami-secure/containers/debian-12/elasticsearch:9.5.7-debian-12-r2
bitnami-secure/containers/debian-12/kibana:9.5.7-debian-12-r2
bitnami-secure/containers/debian-12/kubectl:1.37.3
bitnami-secure/containers/debian-12/redis-cluster:8.10.4-debian-12-r0
bitnami-secure/containers/photon-5/zookeeper:3.9.7@sha256:28479bdc02540b06947fd6d7cf6f909c6853ae839a9038ea3c3526240304d2c0
dremio/busybox:1.38.0-r3-hardened
dremio/dremio-enterprise:26.1.14
jupyterhub/k8s-image-awaiter:4.4.0
kiwigrid/k8s-sidecar:2.14.3
pause:3.10.1
```

## Verifying Container Signatures

Images published for SystemLink Enterprise are signed with
[cosign v3](https://docs.sigstore.dev/cosign/system_config/installation/).

NI's public container signing key is available at
<https://container-keys.ni.dev/containers-1.pem>.

### Verifying an image

Image names in the **Versions** section above omit their registry path. Build
the full image reference as follows:

- **NI containers**—prefix with
  `downloads.artifacts.ni.com/ni-docker/ni/systemlink/`
- **3rd party containers**—prefix with `downloads.artifacts.ni.com/ni-docker/`

For example, to verify `kiwigrid/k8s-sidecar:2.10.1`:

```bash
cosign verify --key https://container-keys.ni.dev/containers-1.pem \
  downloads.artifacts.ni.com/ni-docker/kiwigrid/k8s-sidecar:2.10.1
```

cosign exits with status 0 and reports the following when the signature is
valid:

```text
Verification for downloads.artifacts.ni.com/ni-docker/kiwigrid/k8s-sidecar:2.10.1 --
The following checks were performed on each of these signatures:
  - The cosign claims were validated
  - Existence of the claims in the transparency log was verified offline
  - The signatures were verified against the specified public key
```

cosign then writes the signature payload to standard output, which includes the
`docker-manifest-digest` of the image that was verified.

If an image is unsigned, signed with a different key, or has been modified,
cosign exits with a non-zero status and reports an error such as
`no signatures found`.
