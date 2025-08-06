resource "aws_cloudfront_distribution" "this" {
  enabled             = true
  default_root_object = "index.html"
  comment             = "CloudFront for ${var.origin.origin_id}"

  origin {
    domain_name = var.origin.domain_name
    origin_id   = var.origin.origin_id

    dynamic "s3_origin_config" {
      for_each = var.origin.origin_type == "s3" ? [1] : []
      content {
        origin_access_identity = ""
      }
    }

    dynamic "custom_origin_config" {
      for_each = var.origin.origin_type == "alb" ? [1] : []
      content {
        http_port              = 80
        https_port             = 443
        origin_protocol_policy = "http-only"
        origin_ssl_protocols   = ["TLSv1.2"]
      }
    }
  }

  default_cache_behavior {
    target_origin_id       = var.origin.origin_id
    viewer_protocol_policy = "allow-all"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}
