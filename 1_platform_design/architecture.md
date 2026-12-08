# Multi-Tenant Application Platform

## 1. Purpose

This document describes a shared AWS platform for engineering teams to deploy and monitor containerized applications.

## 2. Scope and assumptions

- The platform is designed for 20 teams initially and can grow to 50 or more.
- The platform runs in AWS eu-central-1.
- The design uses one shared Amazon EKS cluster.
- Each team deploys its applications into its own Kubernetes namespace.
- GitHub Actions builds and deploys container images.
- Amazon ECR stores container images.
- OpenTelemetry collects telemetry and sends it to New Relic.