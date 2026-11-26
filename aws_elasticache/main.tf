terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0"
    }
  }
}

resource "aws_elasticache_serverless_cache" "this" {
  for_each = local.caches

  name = "${local.prefix}-${each.key}"

  engine               = each.value.engine
  network_type         = each.value.network_type
  major_engine_version = each.value.major_engine_version
  description          = each.value.description

  subnet_ids = var.subnet_ids
  security_group_ids = var.vpc_security_group_ids

  kms_key_id = each.value.kms_key_id

  daily_snapshot_time = (
    each.value.engine != "memcached"
    ? each.value.daily_snapshot_time
    : null
  )

  snapshot_retention_limit = (
    each.value.engine != "memcached"
    ? each.value.snapshot_retention_limit
    : null
  )

  snapshot_arns_to_restore = (
    each.value.engine != "memcached"
    ? each.value.snapshot_arns_to_restore
    : null
  )

  user_group_id = try(
    aws_elasticache_user_group.this[each.key].user_group_id,
    null
  )

  dynamic "cache_usage_limits" {
    for_each = (
      each.value.cache_usage_limits != null
      ? [each.value.cache_usage_limits]
      : []
    )

    content {
      dynamic "data_storage" {
        for_each = (
          cache_usage_limits.value.data_storage != null
          ? [cache_usage_limits.value.data_storage]
          : []
        )

        content {
          minimum = data_storage.value.minimum
          maximum = data_storage.value.maximum
          unit    = data_storage.value.unit
        }
      }

      dynamic "ecpu_per_second" {
        for_each = (
          cache_usage_limits.value.ecpu_per_second != null
          ? [cache_usage_limits.value.ecpu_per_second]
          : []
        )

        content {
          minimum = ecpu_per_second.value.minimum
          maximum = ecpu_per_second.value.maximum
        }
      }
    }
  }

  tags = merge(
    local.tags,
    each.value.tags,
    {
      Name = "${local.prefix}-${each.key}"
    }
  )
}