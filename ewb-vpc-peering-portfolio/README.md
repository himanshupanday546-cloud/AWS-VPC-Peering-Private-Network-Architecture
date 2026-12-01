# AWS VPC Peering — Private EC2 Connectivity

A reproducible AWS networking portfolio project based on the **EWB Cloud Labs – AWS VPC Peering Student Project Workbook**.

> **Important:** This repository contains Infrastructure as Code and a reproducible test plan. It does not claim that AWS resources have already been deployed or tested. Add your own AWS screenshots, resource IDs, terminal output and cleanup proof before submitting it for a certificate.

## Project objective

Build two isolated VPCs and connect their private workloads through VPC Peering. Administration is performed through one public bastion host in VPC A. App-A and App-B have **no public IPv4 addresses**.

### Architecture

```mermaid
flowchart TB
    Laptop["Student laptop<br/>SSH key stays local"] -->|TCP 22| IGW["Internet Gateway"]
    IGW --> Bastion["Bastion<br/>10.10.1.10<br/>Public subnet A"]
    subgraph A["VPC A — 10.10.0.0/16"]
      direction TB
      Bastion
      AppA["App-A<br/>10.10.2.10<br/>Private subnet A"]
    end
    subgraph B["VPC B — 10.20.0.0/16"]
      AppB["App-B<br/>10.20.1.10<br/>Private subnet B"]
    end
    AppA <-->|"VPC Peering<br/>private IPv4"| AppB
    Bastion -->|"ProxyJump / SSH"| AppA
    Bastion -->|"ProxyJump / SSH via peering"| AppB
```

## Address plan

| Resource | CIDR / private IPv4 |
|---|---|
| VPC A (`ewb-vpc-a`) | `10.10.0.0/16` |
| Public subnet A | `10.10.1.0/24` |
| Private subnet A | `10.10.2.0/24` |
| Bastion | `10.10.1.10` + public IPv4 |
| App-A | `10.10.2.10`, no public IPv4 |
| VPC B (`ewb-vpc-b`) | `10.20.0.0/16` |
| Private subnet B | `10.20.1.0/24` |
| App-B | `10.20.1.10`, no public IPv4 |

The VPC CIDRs do not overlap. VPC B intentionally has no Internet Gateway and no NAT Gateway.

## What this project demonstrates

- VPC and subnet design with non-overlapping CIDRs.
- Explicit subnet-to-route-table associations.
- Internet Gateway routing for the bastion only.
- Same-account, same-region VPC peering.
- Forward and return routes on both sides.
- Least-privilege inbound SSH and ICMP security-group rules.
- SSH ProxyJump without copying a private key to an EC2 instance.
- Positive, negative and recovery tests.
- Infrastructure teardown and cost-conscious lab hygiene.

## Repository structure

```text
terraform/       Terraform infrastructure
scripts/         SSH config and connectivity test helpers
docs/             Architecture, routing and viva notes
evidence/         Submission evidence checklist/template
```

## Prerequisites

1. An AWS account with permission to manage VPC, EC2, security groups, key pairs and peering.
2. AWS CLI configured locally (`aws configure` or an approved role/profile).
3. Terraform 1.5+.
4. OpenSSH client.
5. A public SSH key. **Never upload your private key, AWS credentials, access keys or `.pem` file to GitHub.**
6. A public IPv4 address from which you will connect to the bastion.

Use the Mumbai region (`ap-south-1`) by default, as suggested by the workbook. Change it only if your lab instructor requires another region.

## Cost and safety warning

EC2 instances, EBS volumes and public IPv4 addresses can incur charges. Pricing and free-tier eligibility depend on your account and current AWS terms. This lab does not create a NAT Gateway. Keep the lab short-lived and run `terraform destroy` after saving your evidence. Do not deploy until you have reviewed the plan and estimated cost.

## Quick start

### 1. Configure AWS CLI

```bash
aws configure
aws sts get-caller-identity
```

Use a named AWS CLI profile if required:

```bash
export AWS_PROFILE=your-profile
```

PowerShell:

```powershell
$env:AWS_PROFILE = "your-profile"
```

### 2. Create an SSH key locally

Linux / macOS / WSL:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/ewb-lab -C "ewb-vpc-peering"
```

PowerShell:

```powershell
ssh-keygen -t ed25519 -f "$HOME\.ssh\ewb-lab" -C "ewb-vpc-peering"
```

Use the **public** key (`ewb-lab.pub`) in Terraform. Keep the private key (`ewb-lab`) local.

### 3. Configure Terraform variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:
- `ssh_public_key`: paste the contents of your `.pub` file.
- `admin_cidr`: your current public IPv4 in CIDR notation, for example `203.0.113.10/32` (replace with your actual address).
- `student_name`: your name for resource tags.
- Keep `enable_peering = false` for the baseline phase.

Do not commit `terraform.tfvars`. It is ignored by Git.

### 4. Baseline deployment (before peering)

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan -out baseline.tfplan
terraform apply baseline.tfplan
```

Connect to App-A through the bastion and verify that App-B is unreachable **before** peering:

```bash
ssh -i ~/.ssh/ewb-lab -J ec2-user@BASTION_PUBLIC_IP ec2-user@10.10.2.10
ping -c 4 10.20.1.10
```

Save the real terminal output in your evidence folder. A timeout/no-reply is expected for this baseline test.

### 5. Enable peering and routes

Change `enable_peering` to `true` in `terraform.tfvars`, then:

```bash
terraform plan -out peering.tfplan
terraform apply peering.tfplan
terraform output
```

The Terraform configuration accepts the same-account, same-region peering request automatically. The connection is active before the peering routes are installed.

### 6. Configure SSH aliases

Run:

```bash
bash ../scripts/create-ssh-config.sh BASTION_PUBLIC_IP
```

Or use the example in [`scripts/ssh_config.example`](scripts/ssh_config.example). Replace the bastion address with the Terraform output. Then:

```bash
ssh ewb-app-a
ssh ewb-app-b
```

The key remains on your laptop. ProxyJump uses the bastion as the network path; it does not turn the bastion into an Internet gateway for VPC B.

### 7. Run connectivity tests

From App-A:

```bash
hostname
hostname -I
ping -c 4 10.20.1.10
```

From App-B:

```bash
hostname
hostname -I
ping -c 4 10.10.2.10
```

Expected after peering and routes: both directions receive replies (normally 0% packet loss once instances are ready). Also verify that App-A and App-B have no public IPv4 address in the EC2 console.

### 8. Controlled failure and recovery

In the AWS console, temporarily remove **only** the App-B inbound ICMP Echo Request rule sourced from `10.10.2.10/32`. Repeat the ping from App-A; it should fail. Restore the exact rule and repeat; it should succeed again. Keep the SSH rule in place.

Capture screenshots of:
1. Rule present and successful ping.
2. Rule removed and failed ping.
3. Rule restored and successful ping.

Do not leave the rule removed.

### 9. Destroy resources

After collecting evidence:

```bash
cd terraform
terraform destroy
```

Confirm in the AWS console that the project VPCs, subnets, route tables, peering, security groups, EC2 instances, EBS volumes and public IPv4 allocations are removed. Check Billing later because usage reporting can lag.

## Route-table design

| Route table | Destination | Target | Purpose |
|---|---|---|---|
| `ewb-rt-a-public` | `0.0.0.0/0` | Internet Gateway | Bastion administration |
| `ewb-rt-a-public` | `10.20.0.0/16` | Peering | Bastion → App-B |
| `ewb-rt-a-private` | `10.20.0.0/16` | Peering | App-A → App-B |
| `ewb-rt-b-private` | `10.10.0.0/16` | Peering | Return path to VPC A |

AWS creates each VPC's local route automatically. Both directions need routes; a one-way route is insufficient.

## Security model

| Security group | Inbound | Source |
|---|---|---|
| Bastion | TCP 22 | `admin_cidr` only |
| App-A | TCP 22 | Bastion private IP `/32` |
| App-A | ICMP Echo Request | App-B private IP `/32` |
| App-B | TCP 22 | Bastion private IP `/32` |
| App-B | ICMP Echo Request | App-A private IP `/32` |

Outbound rules are left at the AWS default allow-all for this educational lab. Default network ACLs are retained. SSH and ICMP are never exposed to `0.0.0.0/0`.

## Acceptance criteria

- [ ] Two VPCs with non-overlapping CIDRs.
- [ ] Three subnets and explicit route-table associations.
- [ ] One Internet Gateway attached only to VPC A.
- [ ] Three EC2 instances; only bastion has a public IPv4 address.
- [ ] Active VPC peering connection.
- [ ] Forward and return peering routes.
- [ ] Baseline ping failure before peering.
- [ ] Bidirectional ping success after peering.
- [ ] App-B SSH through bastion using ProxyJump.
- [ ] Controlled ICMP failure and recovery.
- [ ] Cleanup evidence and no lab resources left running.

## Learning outcomes

This lab illustrates that a peering connection alone does not guarantee reachability. Routing, security groups, subnet associations and return traffic all matter. VPC peering is non-transitive: an A–B peering connection does not automatically connect B to a third VPC through A.

## Source workbook and references

The project design follows the supplied EWB workbook, especially its architecture (page 3), CIDR/resource plan (page 4), route/security configuration (pages 5–10), validation (page 11), deliverables/evaluation (page 13) and cleanup (page 14).

- [EWB Courses](https://ewb-courses.com/) — use the official workbook supplied by your course.
- [Terraform AWS VPC peering resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection)
- [Terraform AWS route resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route)
- [AWS VPC Peering documentation](https://docs.aws.amazon.com/vpc/latest/peering/what-is-vpc-peering.html)
- [AWS VPC pricing](https://aws.amazon.com/vpc/pricing/)

## Submission integrity

Do not fabricate screenshots, ping results, resource IDs, deployment status or a certificate. Replace the evidence placeholders with your own AWS execution results. The workbook evaluates architecture, routing, security, real positive/negative test evidence, report clarity and cleanup.
