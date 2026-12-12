# Upstream built this file by appending one `echo` per node from parallel
# local-exec provisioners. That had three defects on Windows:
#   * `echo <ip> <name>` in PowerShell is Write-Output with TWO arguments, so
#     it emitted the IP and the hostname on separate lines - entries glibc
#     silently ignores, so /etc/hosts gained nothing.
#   * Out-File writes CRLF, gluing a stray  onto every hostname.
#   * workers-node[0] and workers-node[1] append concurrently and collide:
#     "The process cannot access the file ... because it is being used by
#     another process" -> terraform apply fails.
# Every address is a static local, so just generate the whole file at once.
resource "local_file" "hosts_ip" {
  filename = local.hosts_ip_file
  content = join("\n", concat(
    ["${local.haproxy_ip} haproxy"],
    [for i, ip in local.master_ips : "${ip} master-${i}"],
    [for i, ip in local.worker_ips : "${ip} worker-${i}"],
    [""], # trailing newline so `cat >> /etc/hosts` cannot merge lines
  ))
}

resource "null_resource" "haproxy-dns" {
  depends_on = [null_resource.workers-node, local_file.hosts_ip]

  connection {
    type        = "ssh"
    host        = local.haproxy_ip
    user        = "root"
    private_key = file(local.ssh_private_key)
  }

  provisioner "file" {
    source      = local.hosts_ip_file
    destination = "/tmp/hosts_ip.txt"
  }

  provisioner "remote-exec" {
    inline = [
      "cat /tmp/hosts_ip.txt >> /etc/hosts",
    ]
  }
}

resource "null_resource" "master-dns" {
  depends_on = [null_resource.workers-node, local_file.hosts_ip]

  connection {
    type        = "ssh"
    host        = local.master_ips[count.index]
    user        = "root"
    private_key = file(local.ssh_private_key)
  }

  provisioner "file" {
    source      = local.hosts_ip_file
    destination = "/tmp/hosts_ip.txt"
  }

  provisioner "remote-exec" {
    inline = [
      "cat /tmp/hosts_ip.txt >> /etc/hosts",
    ]
  }
  count = 1
}

resource "null_resource" "masters-dns" {
  depends_on = [null_resource.workers-node, local_file.hosts_ip]

  connection {
    type        = "ssh"
    host        = local.master_ips[count.index + 1]
    user        = "root"
    private_key = file(local.ssh_private_key)
  }

  provisioner "file" {
    source      = local.hosts_ip_file
    destination = "/tmp/hosts_ip.txt"
  }

  provisioner "remote-exec" {
    inline = [
      "cat /tmp/hosts_ip.txt >> /etc/hosts",
    ]
  }
  count = var.masters >= 3 ? var.masters - 1 : 0
}

resource "null_resource" "workers-dns" {
  depends_on = [null_resource.workers-node, local_file.hosts_ip]

  connection {
    type        = "ssh"
    host        = local.worker_ips[count.index]
    user        = "root"
    private_key = file(local.ssh_private_key)
  }

  provisioner "file" {
    source      = local.hosts_ip_file
    destination = "/tmp/hosts_ip.txt"
  }
  provisioner "remote-exec" {
    inline = [
      "cat /tmp/hosts_ip.txt >> /etc/hosts",
    ]
  }
  count = var.workers >= 1 ? var.workers : 0
}
