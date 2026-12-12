resource "null_resource" "masters-node" {
  depends_on = [null_resource.workers-node]

  triggers = {
    id = local.master_ips[count.index + 1]
  }

  connection {
    type        = "ssh"
    host        = local.master_ips[count.index + 1]
    user        = "root"
    private_key = file(local.ssh_private_key)
  }

  provisioner "remote-exec" {
    inline = [
      "while [ ! -f /tmp/signal ]; do sleep 2; done"
    ]
  }

  count = var.masters == 3 ? var.masters - 1 : 0
}
