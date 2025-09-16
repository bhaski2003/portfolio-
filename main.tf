provider "aws" {
  region = "ap-south-1" # Adjust this based on your preferred region
}

# Import the existing S3 bucket named "portfolioterrf"
data "aws_s3_bucket" "existing_bucket" {
  bucket = "portfolioterrf"
}

# Set public access policy for the existing S3 bucket
resource "aws_s3_bucket_policy" "portfolioterrf_policy" {
  bucket = data.aws_s3_bucket.existing_bucket.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect    = "Allow",
        Principal = "*",
        Action    = "s3:GetObject",
        Resource  = "arn:aws:s3:::portfolioterrf/*"
      }
    ]
  })
}

# Function to determine content type based on file extension
locals {
  content_type = {
    "html" = "text/html"
    "css"  = "text/css"
    "js"   = "application/javascript"
    "png"  = "image/png"
    "jpg"  = "image/jpeg"
    "jpeg" = "image/jpeg"
    "gif"  = "image/gif"
    "svg"  = "image/svg+xml"
    "json" = "application/json"
  }
}


resource "aws_s3_object" "website_files" {
  for_each = fileset("${path.module}/dist", "**/*")

  bucket = data.aws_s3_bucket.existing_bucket.id
  key    = each.value
  source = "${path.module}/dist/${each.value}"

  # Set Content-Type manually using metadata
  metadata = {
    "content-type" = lookup(local.content_type, regex("\\.(\\w+)$", each.value)[0], "application/octet-stream")
  }

  etag = filemd5("${path.module}/dist/${each.value}")
}



# Output the S3 URL for the website
output "website_url" {
  value = data.aws_s3_bucket.existing_bucket.website_endpoint
}



# # CloudFront distribution to serve content from the existing S3 bucket
# resource "aws_cloudfront_distribution" "cdn" {
#   origin {
#     domain_name = data.aws_s3_bucket.existing_bucket.bucket_regional_domain_name
#     origin_id   = data.aws_s3_bucket.existing_bucket.id
#   }

#   enabled = true

#   default_cache_behavior {
#     allowed_methods  = ["GET", "HEAD"]
#     cached_methods   = ["GET", "HEAD"]
#     target_origin_id = data.aws_s3_bucket.existing_bucket.id

#     forwarded_values {
#       query_string = false

#       # You need to specify a cookies block even if you're not using cookies
#       cookies {
#         forward = "none"
#       }
#     }

#     viewer_protocol_policy = "redirect-to-https"
#   }

#   viewer_certificate {
#     cloudfront_default_certificate = true
#   }

#   restrictions {
#     geo_restriction {
#       restriction_type = "none"
#     }
#   }

#   default_root_object = "index.html"
# }

# # Output the CloudFront distribution URL
# output "cdn_url" {
#   value = aws_cloudfront_distribution.cdn.domain_name
# }
