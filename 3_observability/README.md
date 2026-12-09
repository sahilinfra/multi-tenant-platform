# Platform observability

## Data flow

The OpenTelemetry Collector runs as a DaemonSet in the `observability` namespace. Its Kubernetes chart presets collect container logs and node, pod, and container metrics. Applications can send OTLP logs, metrics, and traces to the in-cluster Collector service:

- OTLP gRPC: `otel-collector.observability.svc.cluster.local:4317`
- OTLP HTTP: `http://otel-collector.observability.svc.cluster.local:4318`

The Kubernetes attributes processor reads `platform.example.com/tenant` from each namespace and adds it as the `tenant.id` resource attribute. The current Team A and Team B namespace manifests already carry this label. New Relic can then filter and facet telemetry by team.

The Collector exports telemetry to New Relic over HTTPS using the EU OTLP endpoint `https://otlp.eu01.nr-data.net`. New Relic account region is separate from the AWS region. If the New Relic account is hosted in the US or Japan, change the endpoint in `2_infrastructure/kubernetes/addons/opentelemetry/application.yaml` to the endpoint for that account.

## Credentials and deployment

The New Relic license key is not stored in this repository. Before syncing the Argo CD application, create the `observability` namespace and a Kubernetes secret named `newrelic-credentials` with the key `license-key`, using your approved secret-management process. Do not commit a Kubernetes Secret containing the real key. The chart references this secret as an environment variable.

The Argo CD application is registered in `2_infrastructure/kubernetes/kustomization.yaml`. After the EKS cluster and Argo CD are deployed, sync the `opentelemetry-collector` application.

Team namespace NetworkPolicies allow egress to the Collector service in the `observability` namespace on TCP ports 4317 and 4318. They also allow PostgreSQL traffic only to the private RDS subnet ranges on TCP 5432; the RDS security group narrows this further to the EKS node security group. Keep these CIDRs aligned with the subnet definitions in Terraform.

Applications need an OpenTelemetry SDK or equivalent instrumentation configured to send OTLP to the Collector. No application code or New Relic key is included in this assessment repository.

## CI pipeline telemetry

The manual GitHub Actions workflow can optionally report one `PlatformPipelineRun` event per run to the New Relic Event API. Configure the repository variable `NEW_RELIC_ACCOUNT_ID`, the secret `NEW_RELIC_LICENSE_KEY`, and optionally `NEW_RELIC_EVENT_ENDPOINT`. If the account is in the EU and the endpoint variable is unset, the workflow uses `https://insights-collector.eu01.nr-data.net`. Set the endpoint to the correct data-center host for a US or Japan account. If the secret or account ID is missing, the workflow skips this optional report. The event reports repository, workflow, branch, run ID, conclusion, and elapsed seconds; it contains no AWS credentials or license-key value.

## Dashboard and SLI/SLO examples

See [dashboard-queries.md](dashboard-queries.md) for sample New Relic queries and a dashboard layout. The SLO values there are starter targets for the assessment, not measured production commitments. Review them with the application owners before using them as service guarantees.

## Assessment scope and limitations

This configuration is an assessment implementation. It defines the Collector deployment and observability strategy, but it does not deploy a cluster, create a New Relic account, or contain credentials. Real application metrics and traces appear only after instrumented applications are deployed and the tenant egress policies allow OTLP traffic.