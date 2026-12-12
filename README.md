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

For identity, authorization and most application-level security labs
(OIDC, token exchange, OpenFGA, Vault, supply chain), the lighter
[k8s-lab](https://github.com/denyall-dev/k8s-lab) is quicker: one command,
HTTPS with a local CA, Keycloak and OpenFGA included.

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

## Lighter alternative

If you do not need real VMs (separate nodes, kubeadm, HAProxy in front), [k8s-lab](https://github.com/denyall-dev/k8s-lab) runs a k3d cluster in Docker with one command, with one node or several (`agents` in its `lab.ini`).

## Thanks

Mykhailo Seheda contributed troubleshooting notes to the setup guide.

## License

[Apache-2.0](LICENSE)
