variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "instance_ami" {
  type = string
}

variable "my_ip" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}