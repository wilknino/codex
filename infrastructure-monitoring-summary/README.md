# Infrastructure Monitoring Summary Demo

Offline PowerShell example that converts synthetic infrastructure metric samples into a concise exception report for an operator to review. It flags values at configurable CPU, memory, and disk thresholds. It does not connect to monitoring systems, page anyone, or change a host.

All included hostnames and values are fictional. This is a reporting example, not a production alerting policy; thresholds and response actions must be agreed with the environment owner.

## Run

```powershell
./Get-MonitoringSummary.ps1
```

Input columns: `HostName`, `SampleTimeUtc`, `CpuPercent`, `MemoryPercent`, `DiskUsedPercent`. Output is `monitoring-exceptions.csv` under `output` by default.

Optional thresholds:

```powershell
./Get-MonitoringSummary.ps1 -CpuThreshold 85 -MemoryThreshold 90 -DiskThreshold 90
```

## Limitations

The sample has only point-in-time readings and cannot establish a trend, root cause, or service impact. Review threshold context, sample freshness, maintenance windows, and runbooks before taking action.

