#!/bin/bash
curl -s https://ssl-config.mozilla.org/ffdhe2048.txt > /etc/haproxy/dhparam
curl -s https://raw.githubusercontent.com/mitchellkrogza/nginx-ultimate-bad-bot-blocker/master/_generator_lists/bad-user-agents.list > /etc/haproxy/block-ua-badbot.txt
echo '1.2.3.4' >> /etc/haproxy/block-ua-custom.txt
curl -s https://raw.githubusercontent.com/ai-robots-txt/ai.robots.txt/refs/heads/main/robots.txt | grep -oP 'User-agent:\s*\K.*' > /etc/haproxy/block-ua-ai-robots.txt
curl -s https://www.digitalocean.com/geo/google.csv | awk -F ',' '{ print $1 }' | grep -v "::/" > /etc/haproxy/digitalocean_ips.txt