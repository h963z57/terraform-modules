ElactiCashe module aws
===

```tf
module "elasticache" {
  source = "git@github.com:h963z57/terraform-modules.git//aws_elasticache"

  env  = "production" # Environment name, e.g. dev, staging, production
  name = "master"     # Module name

  subnet_ids = ["subnet-xxx", "subnet-yyy"] # Private subnets recommended; provide subnet_ids or subnet_id
  # subnet_id = "subnet-xxx"               # Alternative to subnet_ids

  vpc_security_group_ids = ["sg-xxx"]

  caches = [
    {
      name                 = "shared" # Unique cache name
      engine               = "valkey" # valkey | redis | memcached
      # network_type         = "dual_stack" # ipv4 | ipv6 | dual_stack; default: dual_stack
      # major_engine_version = "8"      # Optional; engine-specific version; default: AWS-selected
      # description          = "Shared cache" # Default: Default aws_elasticache description

      # cache_usage_limits = { # Optional; default: null
        # data_storage = {
          # minimum = null # Integer GB; default: unset; omit for 100 MB Valkey billing floor
          # maximum = 1    # Integer GB; default: unset
          # unit    = "GB" # GB only; default: GB
        # }
        # ecpu_per_second = {
          # minimum = null # Integer ECPU/s; default: unset
          # maximum = 1000 # Integer ECPU/s; default: unset
        # }
      # }

      # kms_key_id               = null # KMS key ARN; default: AWS-managed encryption
      # daily_snapshot_time      = null # UTC time, HH:MM; default: unset
      # snapshot_retention_limit = 0    # 0-35 days; 0 = disabled
      # snapshot_arns_to_restore = null # List of snapshot ARNs; default: null

      # users = [ # Optional; default: []; Valkey and Redis only
        # {
          # name                = "nextcloud" # Unique username within cache
          # access_string       = "on ~* +@all" # Redis ACL; default: on ~* +@all
          # authentication_type = "password"  # password | iam; default: password
        # }
      # ]

      # tags = {} # Optional cache-specific tags
    }
  ]

  # user_passwords = { # Optional; required for password-authenticated users
    # shared = {
      # nextcloud = var.NEXTCLOUD_CACHE_PASSWORD
    # }
  # }

  # tags = {} # Optional common tags
}
```

Output
```tf
output "elasticache_caches" {
  value = module.elasticache.caches
}

output "elasticache_endpoints" {
  value = module.elasticache.endpoints
}
```