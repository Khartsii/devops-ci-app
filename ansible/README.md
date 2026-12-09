# Automatic deployment (practical 12)

Deploy runs on the macOS ARM64 self-hosted runner labelled `devops-vm`, only after image succeeds on push to main. Ansible receives the published commit SHA with `-e app_tag=$GITHUB_SHA`.

The runner environment supplies PATH (Ansible venv), ANSIBLE_COLLECTIONS_PATH, DEVOPS_PRIVATE_KEY_FILE, DEVOPS_PUBLIC_KEY_FILE and ANSIBLE_SSH_ARGS (trusted known_hosts). All key files remain outside this repository. Strict host key verification is enabled. No GitHub secrets are required for the public image.

The VM IP is 192.168.56.3 (Host-only). Both playbook health and external Nginx health must succeed. Image pull retries transient network failures before replacing the container. Stop the local runner after the exercise.
