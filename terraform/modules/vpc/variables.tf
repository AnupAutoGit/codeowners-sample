variable "environment" {
  description = "Deployment environment (prod, staging, dev)"
  type        = string
}

variable "cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  validation {
    condition     = can(cidrnetmask(var.cidr_block))
    error_message = "cidr_block must be a valid CIDR notation."
  }
}

variable "azs" {
  description = "Availability zones to span"
  type        = list(string)
}

variable "enable_nat" {
  description = "Whether to provision NAT gateways"
  type        = bool
  default     = true
}

variable "single_nat" {
  description = "Use a single NAT gateway (cheaper, less HA)"
  type        = bool
  default     = false
}
