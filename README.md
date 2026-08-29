Infrastructure as Code (IaC) with Terraform on AWS



Provisioning and managing AWS infrastructure using Terraform — a hands-on DevOps project demonstrating cloud automation, modular infrastructure design, and remote state management.



Overview



Instead of manually creating servers and networking components through the AWS console, this project uses Terraform to automatically create and manage a complete networking and compute stack on AWS: a VPC, public subnet, Internet Gateway, route table, security group, and EC2 instance.



Architecture



Networking Layer



VPC (10.0.0.0/16)

Public Subnet (10.0.1.0/24)

Internet Gateway

Route Table (default route to IGW)



Compute Layer



EC2 instance (Ubuntu 22.04, t2.micro)

Security Group (allows inbound SSH port 22, HTTP port 80)



Infrastructure Flow



Terraform Code → AWS API → Provisioned Resources

Tools \& Technologies

Category	Tool

Infrastructure as Code	Terraform

Cloud Platform	AWS

State Management	S3 (remote backend) + DynamoDB (state locking)

Version Control	Git

AMI Lookup	Terraform aws\_ami data source (auto-fetches latest Ubuntu 22.04 AMI)

Folder Structure

Terraform-AWS-Project/

│

├── main.tf                # Root module — calls vpc and ec2 modules

├── variables.tf            # Root-level input variables

├── outputs.tf               # Root-level outputs (VPC ID, EC2 public IP, etc.)

├── provider.tf              # AWS provider configuration

├── backend.tf                # S3 remote backend + DynamoDB lock config

├── terraform.tfvars           # Variable values

├── README.md

│

└── modules/

&#x20;   ├── vpc/

&#x20;   │   ├── main.tf          # VPC, subnet, IGW, route table

&#x20;   │   ├── variables.tf

&#x20;   │   └── outputs.tf

&#x20;   │

&#x20;   └── ec2/

&#x20;       ├── main.tf          # Security group, EC2 instance, AMI data source

&#x20;       ├── variables.tf

&#x20;       └── outputs.tf

Prerequisites

Terraform installed (terraform -version to check)

AWS CLI installed and configured (aws configure)

An existing EC2 key pair for SSH access

How to Run

Initialize Terraform (downloads the AWS provider and configures the S3 backend):

bash

&#x20;  terraform init

Review the execution plan:

bash

&#x20;  terraform plan

Apply the configuration:

bash

&#x20;  terraform apply



Type yes when prompted.



Get outputs (EC2 public IP, VPC ID, etc.):

bash

&#x20;  terraform output

SSH into the instance:

bash

&#x20;  ssh -i terraform-project-key.pem ubuntu@<instance\_public\_ip>

Tear down when done:

bash

&#x20;  terraform destroy

Remote State



Terraform state is stored remotely in an S3 bucket (versioned) rather than locally, with a DynamoDB table providing state locking to prevent concurrent modifications. This simulates a production-grade collaborative setup where multiple engineers could safely work against the same infrastructure.



Variables

Variable	Description	Default

aws\_region	AWS region to deploy into	us-east-1

vpc\_cidr	CIDR block for the VPC	10.0.0.0/16

public\_subnet\_cidr	CIDR block for the public subnet	10.0.1.0/24

availability\_zone	AZ for the public subnet	us-east-1a

instance\_type	EC2 instance type	t2.micro

key\_name	Name of the EC2 key pair for SSH access	terraform-project-key

Outputs

Output	Description

vpc\_id	ID of the created VPC

public\_subnet\_id	ID of the public subnet

instance\_public\_ip	Public IP of the EC2 instance

security\_group\_id	ID of the security group

Design Decisions \& Notable Challenges

Dynamic AMI lookup instead of a hardcoded AMI ID. The EC2 module uses an aws\_ami data source to always fetch the latest available Ubuntu 22.04 AMI, rather than hardcoding an ID that can go stale, become deprecated, or vary between regions.

Modular from the start. VPC and EC2 resources are separated into reusable modules with clearly defined inputs and outputs, rather than a single flat configuration — making the code easier to extend (e.g., reusing the VPC module for a second environment).

Remote state with locking. Using an S3 backend with DynamoDB locking avoids the risks of local state files (loss, drift, concurrent-edit corruption) and mirrors how state is managed in real team environments.

Full destroy/recreate verified. The entire stack was destroyed and successfully rebuilt from code alone, confirming the configuration is fully reproducible with no manual intervention required.

Learning Outcomes

Infrastructure as Code fundamentals

AWS networking basics (VPC, subnets, routing, gateways)

Terraform state management (remote backends, locking)

Modular infrastructure design

Production infrastructure best practices (variables, outputs, reproducibility)

