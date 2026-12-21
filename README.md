# WordPress on AWS with Terraform
Provisioning a full WordPress stack on EC2 with infrastructure as code.

## Project Summary
In this project I deployed a WordPress site on AWS using Terraform. I set out to
provision every part of the infrastructure, including the EC2 instance and its
security group, entirely through code, so I could create and remove the whole
environment consistently without any manual configuration in the AWS console.

I wrote a user data script that installs WordPress when the instance first
boots, so once I run `terraform apply`, my site is reachable on the instance's
public IP.

## Prerequisites
Before starting, I made sure I had:
- An AWS account with the AWS CLI configured
- Terraform installed
- A key pair in `eu-north-1`, which I created for SSH access in case I needed to troubleshoot

## Architecture
![terraform-wordpress-architecture](architecture)

## Project Structure
```
wordpress-terraform/
├── main.tf               # my provider, security group and EC2 instance
├── variables.tf          # the inputs I declared
├── outputs.tf            # instance details Terraform outputs after apply
├── user-data.sh          # my script that installs WordPress on boot
├── terraform.tfvars      # my variable values (not committed)
├── .terraform.lock.hcl   # records the exact AWS provider version
├── .gitignore            # keeps my state, tfvars and keys out of Git
└── README.md             # my project write-up
```

## Configuration
**main.tf**: I set up the AWS provider in `eu-north-1`, created the security
group and launched the EC2 instance here. I kept the provider configuration in
this file to keep the project structure minimal.

**variables.tf**: I declared my inputs here: the instance type (`t3.micro`), the
AMI, my IP for SSH access and the database password. I marked the password as
sensitive so Terraform hides it in its output.

**terraform.tfvars**: I set my actual values here. I excluded this file from my
GitHub repository because it contains my IP address and the database password.

**outputs.tf**: I output the instance ID so I can see it once `apply` finishes.

**Security group**

| Direction | Port | Allowed from | Purpose |
|-----------|------|--------------|---------|
| Inbound | 80 (HTTP) | Anyone | Lets anyone visit the WordPress site in a browser |
| Inbound | 22 (SSH) | My IP address only | Lets me log in to the server so I can troubleshoot if the setup fails |
| Outbound | All | Anywhere | Lets the server download WordPress and the software needed |

I chose not to open MySQL (3306) because I run the database on the same
instance, so it never needs to be reached from outside.

**User data script**: This script runs automatically the first time the
instance starts. It:
1. Installs the web server (Apache), PHP and the database (MariaDB)
2. Creates the WordPress database and a database user
3. Downloads WordPress into the web folder
4. Fills in `wp-config.php` with the database details

I load the script with `templatefile()`, which lets me pass the database name,
user and password in from Terraform instead of hardcoding them in the script.

## Deployment 

### Step 1: Initialise and validate
- I ran `terraform init` in my project folder, which downloaded the AWS provider (v6.75.0) that Terraform needs to create resources in AWS:

  ```bash
  terraform init
  ```

- I then ran `terraform validate` to check my configuration files for syntax errors and incorrect references before creating anything:

  ```bash
  terraform validate
  ```

### Step 2: Plan
- I ran `terraform plan` to preview exactly what Terraform would create in my AWS account, without making any changes yet:

  ```bash
  terraform plan
  ```

- The plan showed 5 resources to be added: the security group, its two inbound rules (HTTP and SSH), its outbound rule, and the EC2 instance. It also listed the three outputs that would be available once the resources were created.

<img width="759" height="408" alt="image" src="https://github.com/user-attachments/assets/a63476ea-bf08-4582-8847-595c4c99f250" />

### Step 3: Apply
- I ran `terraform apply` to create the resources, and typed `yes` when Terraform asked me to confirm the plan:

  ```bash
  terraform apply
  ```

- Once Terraform had finished creating all 5 resources, it displayed "Apply complete" along with my three outputs: the instance ID, the instance's public IP address and the WordPress URL.

- When it finished, Terraform printed the instance ID, public IP and WordPress URL.

<img width="1197" height="582" alt="image" src="https://github.com/user-attachments/assets/a3b8362f-2707-4403-a039-388e81f72cc6" />
