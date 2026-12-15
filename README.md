# Jenkins to Linux VM maintenance deployment

Assumes Jenkins runs on a Linux agent (or Windows host with a Linux Jenkins agent), and the target VM uses systemd and apt-get or dnf.

## Linux VM setup (one time)
1. Install and enable OpenSSH server; ensure Jenkins can reach TCP port 22 on the VM.
2. Create a dedicated deploy user and add its SSH public key to `~deploy/.ssh/authorized_keys`.
3. Configure passwordless sudo **only for the needed commands**, with `visudo -f /etc/sudoers.d/jenkins-maintenance`:

```
deploy ALL=(root) NOPASSWD: /usr/bin/install, /usr/bin/systemctl, /opt/maintenance/system_maintenance.sh, /usr/bin/tail
```

Adjust paths with `command -v install systemctl tail`. Note: granting root execution of the deployed script allows the deploy identity to run arbitrary root-level code; use a trusted, reviewed repository and tightly protect Jenkins credentials.

## Jenkins setup
1. Install Pipeline and SSH Agent plugins.
2. Add an SSH Username with private key credential, ID `linux-vm-ssh`, for user `deploy`.
3. On the Jenkins Linux agent, install `ssh`, `scp`, `bash`, and `ssh-agent`.
4. Populate the agent's `~/.ssh/known_hosts` with the VM's **verified** SSH host key. Do not blindly trust an unverified key.
5. Commit `Jenkinsfile` and `system_maintenance.sh` to the same Git repository. Create a Pipeline job from SCM pointing at that repository.
6. Set `VM_HOST` to your VM's reachable IP and `VM_USER` to `deploy`, then Build Now.

If Jenkins itself runs as a Windows agent, change the Pipeline to use PowerShell (`powershell`) rather than `sh`, or use a Linux Jenkins agent as described here.

## Verify
- Jenkins console shows deploy, run, and verify stages.
- VM: `sudo systemctl status nginx`
- VM: `sudo cat /var/log/system_maintenance.log`
