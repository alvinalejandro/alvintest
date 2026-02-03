#!/bin/bash
exec > /var/log/user_data.log 2>&1
set -x
yum update -y
# SentinelOne install
SENTINEL_RPM="SentinelAgent_linux_x86_64_v25_4_1_24.rpm"
wget "https://automation-and-orchestration-user-data.s3.eu-west-1.amazonaws.com/Sentinel_One/$SENTINEL_RPM"
rpm -i "$SENTINEL_RPM"
/opt/sentinelone/bin/sentinelctl management token set "${sentinel_token}"
/opt/sentinelone/bin/sentinelctl control start
rm -f "$SENTINEL_RPM"
/opt/sentinelone/bin/sentinelctl control status

# Install Node Exporter
wget https://github.com/prometheus/node_exporter/releases/download/v1.5.0/node_exporter-1.5.0.linux-amd64.tar.gz
tar -xvf node_exporter-1.5.0.linux-amd64.tar.gz
mv node_exporter-1.5.0.linux-amd64/node_exporter /usr/local/bin/

# Create systemd service
cat <<'EOC' | tee /etc/systemd/system/node_exporter.service
[Unit]
Description=Node Exporter
Wants=network-online.target
After=network-online.target

[Service]
User=root
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=default.target
EOC

# Enable and start service
systemctl daemon-reload
systemctl start node_exporter
systemctl enable node_exporter

#Snow Agent Installation
DAT=$(date '+%d%m%y')
TIM=$(date '+%H%M')
SRV=$(hostname)
LOG=/tmp/Snow-update.log

# Function for Linux Snow Agent Installation
LINUX () {
  echo -e "\nLinux Snow Agent Install: $${SRV}\n" | tee -a "$${LOG}"
  if [[ "$${SNOW_AGENT}" == *.rpm ]]; then
    wget -O "/tmp/$${SNOW_AGENT}" "https://snow-dep-lin.s3.eu-west-1.amazonaws.com/$${SNOW_AGENT}"
    rpm -ivh "/tmp/$${SNOW_AGENT}"
    rpm -qa | grep 'snowagent'
  else
    wget -O "/tmp/$${SNOW_AGENT}" "https://snow-dep-lin.s3.eu-west-1.amazonaws.com/$${SNOW_AGENT}"
    dpkg -i "/tmp/$${SNOW_AGENT}"
    dpkg -l | grep -i 'snow'
  fi
  echo -e "\nSnow Agent Version" | tee -a "$${LOG}"
  echo -e "------------------------\n" | tee -a "$${LOG}"
  /opt/snow/snowagent scan && /opt/snow/snowagent send
  sleep 5
  tail -1 /opt/snow/data/.hst.lg
}

# Function for Amazon Linux Snow Agent Installation
AMZLIN () {
  echo -e "\nAmazon Linux Snow Agent Install: $${SRV}\n" | tee -a "$${LOG}"
  if [[ "$${KERNEL_VERSION}" == "4.9.77.31.58.amzn1.x86_64" ]]; then
    SNOW_AGENT="$${SNOW_AGENT}_amazon2013.03"
  fi
  wget -O "/tmp/$${SNOW_AGENT}" "https://snow-dep-lin.s3.eu-west-1.amazonaws.com/$${SNOW_AGENT}"
  rpm -ivh "/tmp/$${SNOW_AGENT}"
  echo -e "\nSnow Agent Version" | tee -a "$${LOG}"
  echo -e "------------------------\n" | tee -a "$${LOG}"
  rpm -qa | grep 'snowagent'
  echo "" | tee -a "$${LOG}"
  /opt/snow/snowagent scan && /opt/snow/snowagent send
  sleep 5
  tail -1 /opt/snow/data/.hst.lg
}

# Main script logic
rm "$${LOG}" 2> /dev/null
unset OS
if [ ! -f /opt/snow/snowagent ]; then
  echo -e "---------------------------------------------" | tee -a "$${LOG}"
  echo -e "Perform Snow Agent Install" | tee -a "$${LOG}"
  echo -e "---------------------------------------------\n" | tee -a "$${LOG}"
  if [ -f /etc/os-release ]; then
      source /etc/os-release
      case "$${ID}" in
          centos|amzn|rhel|ubuntu) OS="$${ID}" ;;
          *) OS="linux" ;;
      esac
  else
      if [ -f /etc/SuSE-release ]; then
          OS="suse"
      elif [ -f /etc/debian_version ]; then
          OS="debian"
      else
          OS="linux"
      fi
  fi

  # Display detected OS
  echo "Detected OS: $${OS}"   

  arch=""
  case $(uname -m) in
    i386|i686) arch="i386" ;;
    x86_64) arch="x64" ;;
    arm) dpkg --print-architecture | grep -q "arm64" && arch="arm64" || arch="arm" ;;
  esac

  case $${OS} in
      "linux"|"suse"|"amzn"|"rhel"|"centos"|"debian"|"ubuntu") SNOW_AGENT="CUPA-IW-LIN-MAR24-snowagent-7.0.0-$${arch}.rpm" ; LINUX ;;
      "amzn") SNOW_AGENT="CUPA-IW-LIN-MAR24-snowagent-7.0.0-$${arch}.rpm" ; AMZLIN ;;
      *) echo "Unsupported OS: $${OS}" ;;
  esac

  echo "Selected Snow Agent: $${SNOW_AGENT}"
else
  echo -e "---------------------------------------------" | tee -a "$${LOG}"
  echo -e "Snow Agent Already Installed" | tee -a "$${LOG}"
  echo -e "---------------------------------------------\n" | tee -a "$${LOG}"
  /opt/snow/snowagent version
fi

# Set cron job
echo -e "SHELL=/bin/bash\nPATH=/sbin:/bin:/usr/sbin:/usr/bin\nMAILTO=root\n0 21 * * 1 root /bin/bash -c \"sleep \\$[RANDOM \% 60 + 1]m\"; nice -n 10 /opt/snow/snowagent -w /opt/snow/ >/dev/null 2>&1" > /etc/cron.d/snowagent

echo -e "\n---------------------------------------------" | tee -a "$${LOG}"
echo -e "End of Snow Agent Deployment" | tee -a "$${LOG}"
echo -e "---------------------------------------------" | tee -a "$${LOG}"
