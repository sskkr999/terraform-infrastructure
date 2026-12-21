output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.main.id
}

output "public_ip" {
  description = "Public IP address of EC2"
  value       = aws_instance.main.public_ip
}

output "private_ip" {
  description = "Private IP address of EC2"
  value       = aws_instance.main.private_ip
}

output "ami_id" {
  description = "AMI used by the EC2 instance"
  value       = data.aws_ami.amazon_linux.id
}