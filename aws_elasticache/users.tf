resource "aws_elasticache_user" "this" {
  for_each = local.users

  user_id = join("-", [
    local.prefix,
    each.value.cache_name,
    each.value.name
  ])

  user_name     = each.value.name
  engine        = each.value.engine
  access_string = each.value.access_string

  authentication_mode {
    type = each.value.authentication_type

    passwords = (
      each.value.authentication_type == "password"
      ? [
          var.user_passwords[each.value.cache_name][each.value.name]
        ]
      : null
    )
  }

  tags = merge(
    local.tags,
    {
      Name  = each.value.name
      Cache = each.value.cache_name
    }
  )
}


resource "aws_elasticache_user" "disabled_default" {
  for_each = local.redis_caches_with_users

  user_id   = "${local.prefix}-${each.key}-default"
  user_name = "default"
  engine    = "redis"

  access_string         = "off ~* -@all"
  no_password_required  = true

  tags = local.tags
}


resource "aws_elasticache_user_group" "this" {
  for_each = local.caches_with_users

  engine        = each.value.engine
  user_group_id = "${local.prefix}-${each.key}-group"

  user_ids = concat(
    [
      for key, user in local.users :
      aws_elasticache_user.this[key].user_id
      if user.cache_name == each.key
    ],
    [
      for key, user in aws_elasticache_user.disabled_default :
      user.user_id
      if key == each.key
    ]
  )

  tags = merge(
    local.tags,
    {
      Name = "${local.prefix}-${each.key}-group"
    }
  )
}