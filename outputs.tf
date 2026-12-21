output "instance_id" {
  description = "The ID of the EC2 instance"
  value       = aws_instance.wordpress-terraform.id
}

output "public_ip" {
  description = "The public IP of the EC2 instance"
  value       = aws_instance.wordpress-terraform.public_ip
}

output "wordpress_url" {
  description = "The URL to access the WordPress site"
  value       = "http://${aws_instance.wordpress-terraform.public_ip}"
}