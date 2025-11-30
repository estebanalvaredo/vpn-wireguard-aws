variable "aws_region" {
  description = "AWS region to deploy resources into."
  type        = string
  default     = "eu-west-1"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "server_name" {
  description = "Tag name for the EC2 instance."
  type        = string
  default     = "vpn-wg-server-tf"
}

variable "admin_ip" {
  description = "Admin public IP for SSH access."
  type        = string
}

variable "client_public_key" {
  description = "Public key of the client (client01)."
  type        = string
}

variable "ssh_key_name" {
  description = "Name of the SSH key-pair in AWS."
  type        = string
}
