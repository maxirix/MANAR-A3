#!/usr/bin/env bash
# Run as root on a dedicated, clean Ubuntu 22.04 amd64 development host.
set -euo pipefail
: "${WAZUH_MANAGER:?Set the Wazuh Cloud manager hostname}"
: "${WAZUH_AGENT_NAME:?Choose a unique test endpoint name}"
[ "$(id -u)" -eq 0 ]
. /etc/os-release
[ "$ID:$VERSION_ID:$(dpkg --print-architecture)" = ubuntu:22.04:amd64 ]
if dpkg-query -W -f='${Status}' wazuh-agent 2>/dev/null | grep -q 'ok installed'; then
  echo 'For a fresh reproduction, start from a clean endpoint.' >&2
  exit 1
fi
key_file=$(mktemp)
trap 'rm -f "$key_file"' EXIT
curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH -o "$key_file"
gpg --batch --yes --dearmor -o /usr/share/keyrings/manar-wazuh.gpg "$key_file"
echo 'deb [signed-by=/usr/share/keyrings/manar-wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main' > /etc/apt/sources.list.d/manar-wazuh.list
apt-get update -qq
export WAZUH_MANAGER WAZUH_AGENT_NAME
DEBIAN_FRONTEND=noninteractive apt-get install -y wazuh-agent=4.14.10-1
read -rsp 'Agent enrollment password: ' registration
printf '\n'
test -n "$registration"
install -m 640 -o root -g wazuh /dev/null /var/ossec/etc/authd.pass
printf '%s\n' "$registration" > /var/ossec/etc/authd.pass
unset registration
systemctl enable wazuh-agent
systemctl restart wazuh-agent
systemctl is-active wazuh-agent
