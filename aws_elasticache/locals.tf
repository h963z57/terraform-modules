locals {
  prefix = lower("${var.env}-${var.name}")

  tags = merge(
    var.tags,
    {
      Environment = var.env
      ManagedBy   = "terraform"
      Module      = "aws_elasticache"
    }
  )

  caches = {
    for cache in var.caches :
    cache.name => cache
  }

  caches_with_users = {
    for key, cache in local.caches :
    key => cache
    if length(cache.users) > 0
  }

  users = {
    for user in flatten([
      for cache in var.caches : [
        for user in cache.users : {
          key                 = "${cache.name}/${user.name}"
          cache_name          = cache.name
          engine              = cache.engine
          name                = user.name
          access_string       = user.access_string
          authentication_type = user.authentication_type
        }
      ]
    ]) : user.key => user
  }

  redis_caches_with_users = {
    for key, cache in local.caches_with_users :
    key => cache
    if cache.engine == "redis" && !contains(
      [for user in cache.users : user.name],
      "default"
    )
  }
}