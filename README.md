# WordPress on AWS with Terraform
Provisioning a full WordPress stack on EC2 with infrastructure as code.

## Project Summary
In this project I deployed a WordPress site on AWS using Terraform. I set out to
provision every part of the infrastructure, including the EC2 instance and its
security group, entirely through code, so I could create and remove the whole
environment consistently without any manual configuration in the AWS console.

I wrote a user data script that installs WordPress when the instance first
boots, so once I run `terraform apply` my site is reachable on the instance's
public IP.

## Prerequisites
Before starting, I made sure I had:
- An AWS account with the AWS CLI configured
- Terraform installed
- A key pair in `eu-north-1`, which I created for SSH access in case I needed to troubleshoot

## Architecture
  <img width="3400" height="2060" alt="image" src="https://github.com/user-attachments/assets/ef0b225e-63a0-447f-bfce-c545558bfaac" />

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
**main.tf:** I set up the AWS provider in `eu-north-1`, created the security
group and launched the EC2 instance here. I kept the provider configuration in
this file to keep the project structure minimal.

**variables.tf:** I declared my inputs here: the instance type (`t3.micro`), the
AMI, my IP for SSH access and the database password. I marked the password as
sensitive so Terraform hides it in its output.

**terraform.tfvars:** I set my actual values here. I excluded this file from my
GitHub repository because it contains my IP address and the database password.

**outputs.tf:** I output the instance ID, the public IP and the WordPress URL, so once `apply` finishes I can see the instance details and open the site straight away.

**Security group:**

| Direction | Port | Source / Destination | Purpose |
|:---------:|:----:|:--------------------:|:-------:|
| Inbound | 80 (HTTP) | Anyone | Lets anyone visit the WordPress site in a browser |
| Inbound | 22 (SSH) | My IP address only | Lets me log in to the server so I can troubleshoot if the setup fails |
| Outbound | All | Anywhere | Lets the server download WordPress and the software needed |

I chose not to open MySQL (3306) because I run the database on the same
instance, so it never needs to be reached from outside.

**User data script (user-data.sh)**: This script runs automatically the first time the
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

  <img width="1197" height="582" alt="image" src="https://github.com/user-attachments/assets/a3b8362f-2707-4403-a039-388e81f72cc6" />

### Step 4: Checking the resources in AWS
- In the EC2 console, I confirmed that the instance Terraform created was in a running state and had passed all of its status checks.

  <img width="1920" height="249" alt="image" src="https://github.com/user-attachments/assets/595a552c-1909-441c-8133-21b560938da1" />

- I then opened the `wordpress-sg` security group to confirm it had the two inbound rules I defined: HTTP on port 80 open to anyone, and SSH on port 22 restricted to my IP address only.

  <img width="1920" height="515" alt="image" src="https://github.com/user-attachments/assets/9993dd56-f36f-4814-a692-32615f719741" />

### Step 5: Setting up WordPress
- I opened the `wordpress_url` output in my browser, which loaded the WordPress installation page. This confirmed my user data script had successfully installed Apache, PHP, MariaDB and WordPress on the instance.

  <img width="1920" height="1008" alt="image" src="https://github.com/user-attachments/assets/eb5d25ea-a5f9-499e-aea0-e15135347d28" />

- I selected my language, entered a site title and created an admin account to complete the WordPress installation. I then logged in to the WordPress dashboard and visited the home page to confirm the site was live on the instance's public IP.

  <img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/74a2b42e-7e2a-4cb8-a89f-b5a658f27a75" />

  <img width="1920" height="1009" alt="image" src="https://github.com/user-attachments/assets/bdcf597c-1b68-4f9c-9c23-ace495c5a130" />

### Step 6: Cleanup
- Once I had confirmed everything worked and taken my screenshots, I ran `terraform destroy` to remove all 5 resources Terraform had created, and typed `yes` to confirm:

  ```bash
  terraform destroy
  ```

- This deleted the EC2 instance, the security group and its rules in one command, so nothing was left running and costing money.

## Design Decisions
- **Infrastructure as code over the console:** I created every resource with Terraform rather than clicking through the AWS console, so the whole environment can be rebuilt or removed identically with a single command.
- **Variables and tfvars over hardcoding:** I kept values like the AMI, instance type, my IP and the database password in variables, with the real values in a git-ignored `terraform.tfvars`, so nothing sensitive ends up in my repository.
- **`templatefile()` for the user data script:** I passed the database details into the script from Terraform, so the password is never written into the script itself.
- **Least-privilege security group:** I opened only what the site needs: HTTP to anyone, SSH from my IP only, and no public access to MySQL.
- **Single instance with a local database:** I ran MariaDB on the same EC2 instance to keep this build simple and cheap. In production, I'd move the database to a managed service so it isn't lost if the instance is replaced.
- **Cost awareness:** I used a `t3.micro` instance and destroyed everything once I'd validated the setup as running instances, public IPv4 addresses and EBS volumes all bill whether or not they're in use.

## Future Improvements
- I'd move the database to Amazon RDS, separating it from the web server for better durability and backups
- I'd add HTTPS with a domain and an SSL certificate, so the site is no longer marked "Not Secure"
- I'd store my Terraform state in a remote S3 backend with state locking, instead of locally
- I'd split the configuration into reusable modules (e.g. `ec2` and `security-group`)
- I'd replace SSH access with AWS Systems Manager Session Manager, removing the need for an inbound SSH port
- I'd enable CloudWatch monitoring and alarms on the instance
