# New Relic Monitoring Setup on AWS EC2

A complete cloud observability setup using New Relic Infrastructure Agent and Logs on AWS EC2 using Terraform (Infrastructure as Code) and a manual shell script method.

---

## Tech Stack

| Tool                        | Purpose                               |
|-----------------------------|---------------------------------------|
| Terraform                   | Provision EC2 + Security Group        |
| AWS EC2                     | Host New Relic agents                 |
| New Relic Infrastructure    | System metrics (CPU, RAM, Disk, Net)  |
| New Relic Logs (Fluent Bit) | Forward system logs to New Relic      |

---

## Architecture

    [ EC2 Instance ]
          |
          |-- New Relic Infra Agent  --> New Relic Cloud (metrics)
          |-- Fluent Bit (NR Logs)   --> New Relic Cloud (logs)

Data flows to New Relic cloud — no local storage needed.

---

## Project Structure

    newrelic-setup/
    |-- main.tf                  # EC2 + Security Group
    |-- variables.tf             # All input variables
    |-- outputs.tf               # Public IP, SSH command
    |-- terraform.tfvars         # Your actual values (fill before apply)
    |-- manual-setup/
    |   |-- install.sh           # Shell script to install NR agents
    |-- README.md

---

## Pre-requisites

- AWS CLI installed and configured (aws configure)
- Terraform installed (>= 1.0)
- New Relic account with License Key
  - Get it from: https://one.newrelic.com/api-keys
- An existing AWS account with:
  - VPC ID
  - Public Subnet ID
  - EC2 Key Pair

---

## Method 1 — Terraform (Recommended)

### Step 1 — Fill terraform.tfvars

    aws_region           = "ap-south-1"
    ami_id               = "ami-0f58b397bc5c1f2e8"
    instance_type        = "t3.medium"
    key_name             = "your-key-pair-name"
    subnet_id            = "subnet-xxxxxxxxx"
    vpc_id               = "vpc-xxxxxxxxx"
    newrelic_license_key = "your-license-key-here"

### Step 2 — Init and Apply

    terraform init
    terraform plan
    terraform apply

Note the instance_public_ip from output.

### Step 3 — SSH into EC2

    ssh -i /path/to/your-key.pem ubuntu@<instance_public_ip>

### Step 4 — Copy and Run install.sh

    # From your local machine
    scp -i /path/to/your-key.pem manual-setup/install.sh ubuntu@<instance_public_ip>:~

    # Inside EC2
    chmod +x install.sh
    ./install.sh your-newrelic-license-key

---

## Method 2 — Manual (Without Terraform)

Spin up any Ubuntu 22.04 EC2 manually from AWS Console, open port 22 in Security Group, then:

    scp -i /path/to/your-key.pem manual-setup/install.sh ubuntu@<instance_public_ip>:~
    ssh -i /path/to/your-key.pem ubuntu@<instance_public_ip>
    chmod +x install.sh
    ./install.sh your-newrelic-license-key

---

## Verify Services on EC2

    sudo systemctl status newrelic-infra

Should show: active (running)

---

## Access Dashboard

Login to: https://one.newrelic.com
Go to: Infrastructure > Hosts
Your EC2 will appear as: newrelic-ec2-server

Logs: Go to Logs > syslog / auth-log

---

## Cleanup

    terraform destroy

---

## Author

Anuj — DevOps and SRE Engineer
Working with AWS, Kubernetes, Terraform, and Observability stacks in production.

GitHub: https://github.com/anuj-devops-sre

