# Secrets Management

This directory contains secret templates and examples. 

**DO NOT COMMIT REAL SECRETS TO GIT.**

Real secrets are managed via Google Secret Manager and injected via the Secret Store CSI Driver.
See `k8s/base/secret-provider.yaml` for the base configuration.
