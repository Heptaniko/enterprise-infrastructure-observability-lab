# Ansible Linux baseline

This playbook configures a **dedicated Ubuntu/Debian lab VM**. It updates apt metadata, installs common operations tools, Node Exporter, Fail2ban and unattended upgrades, and enables the relevant services.

## Prepare

1. Create a disposable Ubuntu Server VM on a host-only or otherwise trusted lab network.
2. Ensure SSH access works with a key and that the account can use sudo.
3. Copy `inventory.ini.example` to `inventory.ini` (the real inventory is ignored by Git).
4. Replace the sample IP and SSH user with the VM's actual connection details.
5. From this directory, install Ansible Core on the control machine.

## Validate and apply

```bash
ansible -i inventory.ini lab_linux -m ping
ansible-playbook --syntax-check -i inventory.ini playbook.yml
ansible-playbook -i inventory.ini playbook.yml --diff
```

Run the playbook a second time and inspect the recap. Package and service tasks should report no changes once the VM is converged.

## Verify on the VM

```bash
systemctl status prometheus-node-exporter
systemctl status fail2ban
systemctl status unattended-upgrades
ss -lnt
```

Node Exporter listens on port 9100 by default. Keep it on a trusted lab network and restrict access at the VM/network firewall. Do not expose it to the public internet.\n\n## Connect the VM to Prometheus\n\nAfter the VM is configured and reachable from the Docker Compose network, edit `config/targets/linux-vm.yml` on the control machine. Replace the empty list with a file-SD target:\n\n```yaml\n- targets:\n    - 192.168.56.20:9100\n  labels:\n    environment: lab\n    role: linux-vm\n```\n\nUse the VM's actual reachable IP, not the example address. Prometheus reads this file every 30 seconds. Confirm the `linux-lab-vm` job is UP at `http://localhost:9090/targets`. The VM must have a route from the Prometheus container; host-only VirtualBox networks may not be reachable from Docker Desktop without additional network configuration.

The playbook deliberately does not change SSH configuration, create users, or enable a firewall; those changes can lock out a VM if its access details are wrong. Review and extend those controls deliberately.
