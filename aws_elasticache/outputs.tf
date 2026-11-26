output "caches" {
  description = "Created ElastiCache Serverless caches"

  value = {
    for key, cache in aws_elasticache_serverless_cache.this :
    key => {
      id                  = cache.id
      name                = cache.name
      network_type        = cache.network_type
      arn                 = cache.arn
      engine              = cache.engine
      full_engine_version = cache.full_engine_version

      endpoint = {
        address = try(cache.endpoint[0].address, null)
        port    = try(cache.endpoint[0].port, null)
      }

      reader_endpoint = {
        address = try(cache.reader_endpoint[0].address, null)
        port    = try(cache.reader_endpoint[0].port, null)
      }

      user_group_id = try(
        aws_elasticache_user_group.this[key].user_group_id,
        null
      )

      users = {
        for user_key, user in local.users :
        user.name => {
          id       = aws_elasticache_user.this[user_key].user_id
          username = user.name
        }
        if user.cache_name == key
      }
    }
  }
}

output "endpoints" {
  description = "ElastiCache endpoints"

  value = {
    for key, cache in aws_elasticache_serverless_cache.this :
    key => try(cache.endpoint[0].address, null)
  }
}

output "arns" {
  description = "ElastiCache ARNs"

  value = {
    for key, cache in aws_elasticache_serverless_cache.this :
    key => cache.arn
  }
}

output "user_group_ids" {
  description = "ElastiCache user group IDs"

  value = {
    for key, group in aws_elasticache_user_group.this :
    key => group.user_group_id
  }
}