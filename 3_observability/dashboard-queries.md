# Sample New Relic dashboard: Multi-Tenant Platform

Create a dashboard with the following panels after the Collector and optional GitHub Actions event reporting are configured. These queries are examples; confirm the exact metric names and attributes in New Relic Data Explorer after telemetry arrives.

## CI/CD pipeline

The workflow reports custom `PlatformPipelineRun` events when `NEW_RELIC_ACCOUNT_ID` and `NEW_RELIC_LICENSE_KEY` are configured.

**Workflow success percentage**

```nrql
FROM PlatformPipelineRun
SELECT percentage(count(*), WHERE conclusion = 'success')
TIMESERIES 1 day
```

**Workflow duration, median and p95**

```nrql
FROM PlatformPipelineRun
SELECT percentile(durationSeconds, 50, 95)
FACET workflow
TIMESERIES 1 day
```

**Failed or cancelled runs**

```nrql
FROM PlatformPipelineRun
SELECT count(*)
WHERE conclusion != 'success'
FACET conclusion
TIMESERIES 1 day
```

## Tenant resource usage

The Collector attaches `tenant.id` from each Kubernetes namespace label. After verifying the ingested metric names in Data Explorer, use panels for CPU and memory by tenant, pod restarts, and pending pods. Example kubelet metric names to look for include `k8s.pod.cpu.usage` and `k8s.pod.memory.working_set`.

Example query, if the metric is ingested under this name:

```nrql
FROM Metric
SELECT average(`k8s.pod.cpu.usage`)
FACET tenant.id
TIMESERIES 5 minutes
```

## Application service health

After services are instrumented, create per-tenant panels for request rate, error percentage, and p95 request latency using the application's OTLP metrics or spans. Add `tenant.id` to each query or facet so one team's traffic is distinguishable from another's.

## Starter SLI/SLO targets

| Signal | Example target | Dashboard view |
|---|---:|---|
| Application availability | 99.9% per month | Successful requests divided by total requests |
| Request latency | 95% under 300 ms | p95 request duration by tenant and service |
| CI workflow success | At least 95% over 30 days | Successful `PlatformPipelineRun` events divided by all runs |
| Capacity | Alert before namespace quota saturation | CPU and memory request usage versus namespace quota |

The application availability and latency targets are placeholders because this repository does not include a real service workload. Choose final targets from user-facing service expectations and measured baseline data.

## Alert recommendations

Create alert conditions after confirming the final metric names and baselines in New Relic:

- **Pipeline failures:** alert when two consecutive `PlatformPipelineRun` events have a `conclusion` other than `success`; include the run URL in the notification if that field is added to the event.
- **Tenant capacity:** warn when a namespace uses more than 80% of its CPU or memory request quota for 10 minutes; page the platform team if it exceeds 95% or pods remain pending for more than 5 minutes.
- **Telemetry delivery:** alert when Collector exporter send failures remain above zero for 5 minutes or Collector pods are unavailable.
- **Application SLO:** alert on burn rate for request availability and latency only after the service emits request metrics/spans and the owners approve the SLO targets.

These are assessment recommendations, not deployed New Relic alert policies. Tune thresholds after a workload baseline exists.