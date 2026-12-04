# AWS VPC Infrastructure with Terraform

An Infrastructure as Code project that provisions a multi-subnet AWS VPC with public and private networking. It uses Terraform and the AWS provider to create the network components and a small Ubuntu EC2 instance in a public subnet.

## What this project creates

- One VPC, using a configurable CIDR block (default: `10.0.0.0/16`)
- Two public and two private subnets across the first available Availability Zones
- An Internet Gateway and public route table for internet access to public subnets
- An Elastic IP and NAT Gateway, with a private route table for outbound internet access from private subnets
- A security group and an Ubuntu 24.04 EC2 instance in the first public subnet
- Terraform outputs for the VPC ID, subnet IDs, and NAT Gateway public IP

## Architecture

```text
Internet
   |
Internet Gateway
   |
Public route table
   +-- Public subnet 0: Ubuntu EC2 instance and NAT Gateway (Elastic IP)
   +-- Public subnet 1
           |
           +-- NAT Gateway provides outbound internet access to:
               +-- Private subnet 0
               +-- Private subnet 1
                   (private route table)
```

Public subnets route directly to the Internet Gateway. Private subnets use the NAT Gateway for outbound internet access and do not receive public IPs automatically.

## Configuration

| Setting | Default | Description |
| --- | --- | --- |
| AWS region | `ap-south-1` | Set in `providers.tf` |
| `name` | `atul` | Prefix used in resource names |
| `cidr-range` | `10.0.0.0/16` | VPC IPv4 CIDR block |
| `public-subnet-cidrs` | `10.0.1.0/24`, `10.0.2.0/24` | Public subnet CIDR blocks |
| `private-subnet-cidrs` | `10.0.11.0/24`, `10.0.12.0/24` | Private subnet CIDR blocks |
| `ports` | `22`, `80`, `443` | TCP ports allowed by the instance security group |

Subnet CIDR lists are mapped to available Availability Zones by index. The EC2 instance and NAT Gateway are placed in the first public subnet.

## Prerequisites

- An AWS account and credentials with permission to manage the resources in this configuration
- [Terraform](https://developer.hashicorp.com/terraform/install)
- AWS credentials configured through a supported method, such as an AWS CLI profile, environment variables, or an IAM role

The AWS region is currently set to `ap-south-1`. Change the provider configuration in `providers.tf` if you want to use another region.

## Deploy

From the project directory:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Review the plan before applying. Terraform will prompt for confirmation unless you pass additional options.

To customize values for a run, pass Terraform variables, for example:

```bash
terraform plan -var='name=my-vpc'
```

Avoid committing credentials, state files, or secret variable files to source control.

## Outputs

After deployment, inspect the output values with:

```bash
terraform output
```

- `vpc_id` — ID of the VPC
- `public_subnet_ids` — IDs of the public subnets
- `private_subnet_ids` — IDs of the private subnets
- `nat_gateway_public_ip` — public Elastic IP associated with the NAT Gateway

## Security and cost notes

- **Restrict SSH before using this beyond a demo.** The current security group allows TCP ports `22`, `80`, and `443` from `0.0.0.0/0`, making SSH reachable from any IPv4 address. Limit SSH to a trusted source CIDR and review the web ports for your use case.
- The EC2 instance is assigned a public IP. Do not store sensitive data on it or expose services you have not secured.
- NAT Gateways and Elastic IPs can incur AWS charges while allocated or in use. Check current AWS pricing for your region.
- Use `terraform destroy` when you no longer need the infrastructure. Review the proposed destroy plan before confirming.

## Clean up

```bash
terraform destroy
```

## LinkedIn project description

**Built an AWS VPC using Terraform.** This project provisions a VPC with public and private subnets across Availability Zones, an Internet Gateway for public routing, and a NAT Gateway for outbound connectivity from private subnets. It also deploys an Ubuntu EC2 instance and configures route tables, subnet associations, and security group rules as code.

This project helped me practice Terraform variables, `for_each`, data sources, resource dependencies, and AWS networking fundamentals. I also added validation and outputs to make the configuration easier to review and operate.

`#AWS` `#Terraform` `#InfrastructureAsCode` `#CloudComputing` `#DevOps`
