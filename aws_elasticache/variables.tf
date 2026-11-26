variable "env" {
  description = "Environment name"
  type        = string
}

variable "name" {
  description = "ElastiCache module name"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs in different Availability Zones"
  type        = list(string)

  validation {
    condition = (
      length(var.subnet_ids) >= 2 &&
      length(var.subnet_ids) <= 3
    )

    error_message = "Provide 2 or 3 subnet IDs."
  }
}

variable "vpc_security_group_ids" {
  description = "List of VPC security group IDs"
  type        = list(string)
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}

variable "caches" {
  description = "List of ElastiCache Serverless caches"

  type = list(object({
    name                 = string
    engine               = string
    network_type         = optional(string, "dual_stack")
    major_engine_version = optional(string)

    description = optional(
      string,
      "Default aws_elasticache description"
    )

    kms_key_id               = optional(string)
    daily_snapshot_time      = optional(string)
    snapshot_retention_limit = optional(number, 0)
    snapshot_arns_to_restore = optional(list(string))

    cache_usage_limits = optional(object({
      data_storage = optional(object({
        minimum = optional(number)
        maximum = optional(number)
        unit    = optional(string, "GB")
      }))

      ecpu_per_second = optional(object({
        minimum = optional(number)
        maximum = optional(number)
      }))
    }))

    users = optional(list(object({
      name                = string
      access_string       = optional(string, "on ~* +@all")
      authentication_type = optional(string, "password")
    })), [])

    tags = optional(map(string), {})

  }))

  default = []

  validation {
    condition = alltrue([
      for cache in var.caches :
      contains(["valkey", "redis", "memcached"], cache.engine)
    ])

    error_message = "Engine must be valkey, redis or memcached."
  }

  validation {
    condition = alltrue([
      for cache in var.caches :
      contains(["ipv4", "ipv6", "dual_stack"], cache.network_type)
    ])

    error_message = "Network type must be ipv4, ipv6 or dual_stack."
  }

  validation {
    condition = length(var.caches) == length(distinct([
      for cache in var.caches : cache.name
    ]))

    error_message = "Cache names must be unique."
  }

  validation {
    condition = alltrue([
      for cache in var.caches :
      cache.engine != "memcached" || length(cache.users) == 0
    ])

    error_message = "Memcached does not support ACL users."
  }

  validation {
    condition = alltrue(flatten([
      for cache in var.caches : [
        for user in cache.users :
        contains(["password", "iam"], user.authentication_type)
      ]
    ]))

    error_message = "Authentication type must be password or iam."
  }

  validation {
    condition = alltrue([
      for cache in var.caches :
      length(cache.users) == length(distinct([
        for user in cache.users : user.name
      ]))
    ])

    error_message = "User names must be unique within each cache."
  }
}

variable "user_passwords" {
  description = "Passwords indexed by cache name and user name"
  type        = map(map(string))
  sensitive   = true
  default     = {}
}