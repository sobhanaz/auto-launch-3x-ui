#!/bin/bash

# ASCII Art Banner
BANNER_TEXT="""\033[95m
 ####   ###   ####   #   #   ###   #   #   ###   #####
#      #   #  #   #  #   #  #   #  ##  #  #   #     #
 ###   #   #  ####   #####  #####  # # #  #####    #
    #  #   #  #   #  #   #  #   #  #  ##  #   #   #
####    ###   ####   #   #  #   #  #   #  #   #  #####
\033[0m"""

echo -e "$BANNER_TEXT"

# Generate a random alphanumeric string of the given length
rand() { LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c "$1"; }

# Define default values.
# Credentials, port and web path are generated on every run, so no secret is
# ever hardcoded in this file. The domain has no default and is required.
DEFAULT_sslDOMAIN="gmail.com"
DEFAULT_CUSTOMIZE="y"
DEFAULT_USERNAME="admin$(rand 6)"
DEFAULT_PASSWORD="$(rand 16)"
DEFAULT_PORT="$(shuf -i 20000-60000 -n 1)"
DEFAULT_WEB_BASE_PATH="/$(rand 12)"

# Create a menu for user input with defaults
read -p "Enter ssl email domain (default: $DEFAULT_sslDOMAIN): " sslDOMAIN
sslDOMAIN=${sslDOMAIN:-$DEFAULT_sslDOMAIN}

DOMAIN=""
while [ -z "$DOMAIN" ]; do
    read -p "Enter your Domain Name (e.g. panel.example.com): " DOMAIN
done

read -p "Enter username (default: $DEFAULT_USERNAME): " username
username=${username:-$DEFAULT_USERNAME}

read -p "Enter password (default: $DEFAULT_PASSWORD): " password
password=${password:-$DEFAULT_PASSWORD}

read -p "Enter port number (default: $DEFAULT_PORT): " port
port=${port:-$DEFAULT_PORT}

read -p "Enter web base path (default: $DEFAULT_WEB_BASE_PATH): " web_base_path
web_base_path=${web_base_path:-$DEFAULT_WEB_BASE_PATH}

# "Customize panel settings" answer fed to the 3X-UI installer
customize="$DEFAULT_CUSTOMIZE"

# Generate random username if needed
USERNAME=$(tr -dc A-Za-z0-9 </dev/urandom | head -c 8)
EMAIL="${USERNAME}@${sslDOMAIN}"

echo "Randomized Email: $EMAIL"

# Run the following commands with sudo
sudo -i <<EOF
apt update
apt install curl -y
apt install socat -y
curl https://get.acme.sh | sh
~/.acme.sh/acme.sh --set-default-ca --server letsencrypt
~/.acme.sh/acme.sh --register-account -m $EMAIL
~/.acme.sh/acme.sh --issue -d $DOMAIN --standalone

# Attempt to install the certificate and show the result in the terminal
if ~/.acme.sh/acme.sh --installcert -d $DOMAIN --key-file /root/private.key --fullchain-file /root/cert.crt; then
    echo "Certificate installation successful."
else
    echo "Certificate installation failed."
fi
EOF

# Run the second script and provide the answers
bash <(curl -Ls https://raw.githubusercontent.com/MHSanaei/3x-ui/main/install.sh) << EOF
$customize
$username
$password
$port
$web_base_path
EOF

echo
echo "Panel URL : https://$DOMAIN:$port$web_base_path"
echo "Username  : $username"
echo "Password  : $password"
echo "Save these now; they are not stored anywhere by this script."
