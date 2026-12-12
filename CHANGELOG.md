# Changelog

Every release of k8s-vm-lab, newest first. Since 0.1.0 this file is written by
[release-please](https://github.com/googleapis/release-please) from the commit
messages; the component versions of each release are on its
[GitHub release](https://github.com/denyall-dev/k8s-vm-lab/releases).

## [0.1.2](https://github.com/denyall-dev/k8s-vm-lab/compare/v0.1.1...v0.1.2) (2026-12-12)


### Documentation

* main is protected; how to merge the release PR ([#3](https://github.com/denyall-dev/k8s-vm-lab/issues/3)) ([379c08b](https://github.com/denyall-dev/k8s-vm-lab/commit/379c08bce21634f8ac7803b4302143840ba929e0))

## [0.1.1](https://github.com/denyall-dev/k8s-vm-lab/compare/v0.1.0...v0.1.1) (2026-12-12)


### Documentation

* contributing guide; PR titles follow Conventional Commits ([#1](https://github.com/denyall-dev/k8s-vm-lab/issues/1)) ([64116da](https://github.com/denyall-dev/k8s-vm-lab/commit/64116dae08e236d6f86c0318f71a410df0bfa5ee))

## 0.1.0 (2026-12-12)

The first release: everything the lab could do on that date.

### Features

* A kubeadm cluster on local VMs with Terraform: one control plane, two workers, an HAProxy load balancer, an NFS server and PostgreSQL on separate VMs; Multipass (macOS) or Vagrant/VirtualBox
* Apps: Argo CD, ingress-nginx, metrics-server, kube-prometheus-stack (Prometheus, Grafana, Alertmanager), NFS provisioner, Vault with auto-unseal from a Kubernetes Secret, External Secrets Operator

### Documentation

* README: what this lab is for, which lab when (with k8s-lab), setup guides for macOS and VirtualBox
