# k8s-vm-lab

A multi-node Kubernetes lab on virtual machines on your own laptop, built with Terraform and kubeadm. It is the environment for the hands-on labs on [denyall.dev](https://denyall.dev). The cluster hosts the applications the labs use: ArgoCD, Vault, Grafana, Prometheus and External Secret Operator, etc.

Three platform-specific setups are provided. Each produces the same cluster topology by default - an HAProxy load balancer, one control plane node, and two worker nodes - but uses different virtualization backends.

---

## What this lab is for

A small but real Kubernetes cluster: separate machines for the load balancer,
the control plane and the workers, built with kubeadm the way many
self-managed clusters are. Every node is a full Ubuntu VM you can SSH into.
Use it for what a cluster in containers cannot show:

- **Node and control-plane security.** kubelet configuration and
  authentication, API server and etcd flags, certificates kubeadm generates,
  audit logging, encryption at rest, admission plugins, running
  kube-bench (CIS benchmark) against a kubeadm cluster and fixing findings.
- **Host hardening.** kernel parameters, AppArmor/seccomp profiles on a real
  kernel, container runtime (containerd) configuration, what a privileged pod
  or a hostPath mount can reach on the node.
- **Multi-node behaviour.** scheduling across workers, taints, drains, node
  failure (stop a VM), DaemonSets, NetworkPolicy and pod traffic between
  nodes over the CNI (Flannel).
- **Infrastructure outside the cluster.** an HAProxy load balancer in front of
  the API server and the ingress, an NFS server for persistent volumes,
  PostgreSQL on a separate VM: the shape of an on-prem or data-centre setup.
- **Operations and observability.** Prometheus, Grafana and Alertmanager
  are installed: metrics for every node and workload, alerts, detecting
  attacks or misconfiguration from metrics.
- **GitOps and secrets.** Argo CD, Vault and External Secrets Operator, as in
  the lighter lab.
- **CKA/CKS-style practice.** upgrading a kubeadm cluster, restoring etcd,
  troubleshooting a broken node or kubelet.

What it costs: four VMs take about 11 GB of RAM and one CPU core even when
idle, about 18 GB of disk, and `sudo` to set up the host network on the first
start and after every VM restart. Applications are served over plain HTTP.

For a CI/CD pipeline with a free GitHub organization (code to running app,
then DevSecOps on top), identity, authorization and most application-level
security labs, use the lighter [k8s-lab](https://github.com/denyall-dev/k8s-lab):
one command, HTTPS with a local CA, Keycloak and OpenFGA included, and the
pipeline already wired. See [Which lab when](#which-lab-when).

---

## Setup Guides

Choose the guide that matches your operating system and hypervisor.

| Platform | Hypervisor | Provisioner | Guide |
|----------|------------|-------------|-------|
| Windows (Pro/Enterprise) | Hyper-V | Multipass + Terraform | [windows/README.md](local-k8s/scripts/windows/README.md) |
| Windows (Home) | VirtualBox | Vagrant + Terraform | [virtual-box/README.md](local-k8s/scripts/virtual-box/README.md) |
| macOS | QEMU | Multipass + Terraform | [macos/README.md](local-k8s/scripts/macos/README.md) |

> **Which setup should I use?**
>
> - **Windows Pro/Enterprise with Hyper-V enabled** - use the Hyper-V setup. It is the primary tested configuration.
> - **Windows Home or Hyper-V unavailable** - use the VirtualBox setup. 
> - **macOS (Apple Silicon or Intel)** - use the macOS setup with QEMU driver.

---

## Documentation

Additional reference materials are available in the [docs/](local-k8s/docs/) directory.

| Document | Description |
|----------|-------------|
| [Lab Setup Guide](local-k8s/docs/setup-guide.md) | Step-by-step setup instructions with hardware requirements and prerequisites |
| [Kubernetes Configuration](local-k8s/docs/k8s-conf.md) | Cluster architecture, network configuration, provisioning flow, and cloud-init templates |
| [Vault + ESO Architecture](local-k8s/docs/vault-eso-architecture.md) | Vault deployment, initialization, and External Secrets Operator integration |
| [macOS QEMU Networking](local-k8s/docs/macos-qemu-networking.md) | Dual-NIC networking architecture for macOS with QEMU hypervisor |
| [Troubleshooting](local-k8s/docs/troubleshooting.md) | Common issues and fixes for Multipass on Windows |

---

## Repository Structure

```
k8s-vm-lab/
  local-k8s/
    docs/                          # Reference documentation
    scripts/
      windows/                     # Hyper-V + Multipass setup
      virtual-box/                 # VirtualBox + Vagrant setup
      macos/                       # QEMU + Multipass setup
```

---

## Cluster Topology

All three setups create the same four-node cluster.

| Node | Role | Services |
|------|------|----------|
| haproxy | Load balancer | HAProxy, NFS server, PostgreSQL |
| master-0 | Control plane | Kubernetes API server, etcd, scheduler |
| worker-0 | Worker | Application workloads |
| worker-1 | Worker | Application workloads |

Applications deployed by Terraform after cluster creation:

| Application | Purpose |
|-------------|---------|
| NGINX Ingress | Ingress controller for HTTP routing |
| NFS Provisioner | Dynamic persistent volume provisioning |
| ArgoCD | GitOps continuous delivery |
| Vault | Secrets management |
| Prometheus + Grafana | Monitoring and dashboards |

---

## Versions and releases

Releases follow [semantic versioning](https://semver.org) and are made by
[release-please](https://github.com/googleapis/release-please). Each
[release](https://github.com/denyall-dev/k8s-vm-lab/releases) lists what changed and
a table of every component version it deploys; [CHANGELOG.md](CHANGELOG.md)
has the whole history.

| Version part | Changes when | Commit prefix |
| --- | --- | --- |
| patch `0.1.x` | fixes, documentation, component updates that need nothing from you | `fix:` `docs:` `deps:` |
| minor `0.x.0` | a new component, command or topic; until 1.0 also breaking changes | `feat:`, breaking: `feat!:` |
| major `x.0.0` | from 1.0 on: a change that needs a new `lab.ini` or a rebuilt cluster | `feat!:` / `BREAKING CHANGE:` |

To use a release: `git checkout v0.1.0`.

Changes come in as pull requests, squash-merged, so each PR title becomes one
commit on `main` and one line in the release notes. Titles follow
[Conventional Commits](https://www.conventionalcommits.org) (`feat: …`,
`fix: …`, `docs: …`, `deps: …`), which a check enforces. How to contribute:
[CONTRIBUTING.md](CONTRIBUTING.md).

## Which lab when

Two labs, same idea (a platform from Git, secrets from Vault), different depth.
Rule of thumb: start with **k8s-lab**; take **k8s-vm-lab** when the topic is
the nodes or the control plane themselves.

| You want to learn or show | k8s-lab (k3d in Docker) | k8s-vm-lab (kubeadm on VMs) |
| --- | --- | --- |
| A full CI/CD pipeline with a free GitHub org: code → CI → image → GitOps → running app | **yes**, wired: `./lab apps`, `deploy-key`, `runner` ([docs/cicd.md](https://github.com/denyall-dev/k8s-lab/blob/main/docs/cicd.md)) | Argo CD is there, the pipeline is not wired |
| DevSecOps on that pipeline: scanning, SBOM, signing, admission policies, attacks on CI | **yes** | possible, more manual |
| Identity and authorization: OIDC, token exchange, workload identity, OpenFGA | **yes**, Keycloak and OpenFGA included, HTTPS | no Keycloak/OpenFGA |
| Secrets: Vault + External Secrets | yes | yes |
| TLS and PKI: cert-manager, local CA, mTLS | **yes** | HTTP only |
| Scheduling, drains, node failure, NetworkPolicy across nodes | yes, with `agents` (nodes are containers) | **yes**, real VMs |
| kubelet, API server, etcd flags; audit logs; encryption at rest; kube-bench | no | **yes** |
| Kernel, AppArmor/seccomp, containerd, what a privileged pod reaches on a host | no (one shared kernel) | **yes** |
| Load balancer, NFS, a database outside the cluster | no | **yes** (HAProxy, NFS, PostgreSQL VMs) |
| Metrics and alerts: Prometheus, Grafana | no | **yes** |
| CKA/CKS practice: kubeadm upgrade, etcd restore, broken node | no | **yes** |
| A talk or workshop demo on a laptop | **yes**: about 40 s from stopped to ready | slow: minutes, `sudo` after each VM restart |

What they cost on an Apple Silicon Mac, idle:

| | k8s-lab | k8s-vm-lab |
| --- | --- | --- |
| RAM | Docker Desktop with ≥ 6 GB; measured 7.4 GB in its VM (one node) | about 11 GB for four VMs |
| CPU | about 0.4 core | about 1 core |
| Disk | about 2 GB | about 18 GB |
| First start | about 8 minutes, one command | about 10 minutes, Terraform, `sudo` |
| Needs | Docker | Multipass (or Vagrant/VirtualBox), Terraform, `sudo` |

## Thanks

Mykhailo Seheda contributed troubleshooting notes to the setup guide.

## License

[Apache-2.0](LICENSE)
