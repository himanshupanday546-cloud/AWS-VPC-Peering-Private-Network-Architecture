variable "aws_region" {
  description = "AWS region for all lab resources."
  type        = string
  default     = "ap-south-1"
}

variable "student_name" {
  description = "Student name used for resource tags."
  type        = string
  default     = "Anshul Pandey"
}

variable "admin_cidr" {
  description = "Your current public IPv4 CIDR allowed to SSH to the bastion. Use /32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.admin_cidr)) && can(regex("/32$", var.admin_cidr))
    error_message = "admin_cidr must be a valid single IPv4 address in /32 notation."
  }
}

variable "ssh_public_key" {
  description = "Contents of your local SSH public key. Never provide the private key."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp256) ", var.ssh_public_key))
    error_message = "Provide the contents of a supported SSH public key (.pub), not a private key."
  }
}

variable "instance_type" {
  description = "Small x86 instance type; verify current account pricing before deployment."
  type        = string
  default     = "t3.micro"
}

variable "enable_peering" {
  description = "False for the baseline test; set true to create peering and all peering routes."
  type        = bool
  default     = false
}
