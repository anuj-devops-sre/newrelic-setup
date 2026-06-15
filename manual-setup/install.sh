#!/bin/bash
# Usage: ./install.sh <YOUR_NEWRELIC_LICENSE_KEY>

LICENSE_KEY=$1

if [ -z "$LICENSE_KEY" ]; then
  echo "ERROR: License key required. Usage: ./install.sh <LICENSE_KEY>"
  exit 1
fi

echo "=== Installing New Relic Infrastructure Agent ==="
curl -fsSL https://download.newrelic.com/infrastructure_agent/gpg/newrelic-infra.gpg | sudo gpg --dearmor -o /etc/apt/trusted.gpg.d/newrelic-infra.gpg
echo "deb https://download.newrelic.com/infrastructure_agent/linux/apt jammy main" | sudo tee /etc/apt/sources.list.d/newrelic-infra.list
sudo apt-get update
sudo apt-get install -y newrelic-infra

sudo tee /etc/newrelic-infra.yml > /dev/null <<NRCFG
license_key: $LICENSE_KEY
display_name: newrelic-ec2-server
log_file: /var/log/newrelic-infra/newrelic-infra.log
NRCFG

sudo systemctl enable newrelic-infra
sudo systemctl start newrelic-infra

echo ""
echo "=== Installing New Relic Logs (Fluent Bit) ==="
curl -fsSL https://raw.githubusercontent.com/newrelic/fluent-bit-package/main/scripts/install.sh | sudo sh

sudo tee /etc/newrelic-infra/logging.d/syslog.yml > /dev/null <<LOGCFG
logs:
  - name: syslog
    file: /var/log/syslog
    attributes:
      logtype: linux_messages
  - name: auth-log
    file: /var/log/auth.log
    attributes:
      logtype: linux_auth
LOGCFG

sudo systemctl restart newrelic-infra

echo ""
echo "=== Verifying Services ==="
sudo systemctl status newrelic-infra --no-pager

echo ""
echo "Done. Check your New Relic dashboard at: https://one.newrelic.com"
