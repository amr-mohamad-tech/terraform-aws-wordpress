terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
  # Configure the AWS Provider
}

resource "aws_instance" "wordpress-terraform" {
  ami           = var.instance_ami
  instance_type = var.instance_type
  key_name      = "wordpress-terraform"
}

