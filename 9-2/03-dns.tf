# Everything here is off unless domain_name is set.

data "aws_route53_zone" "this" {
  count        = local.use_https ? 1 : 0
  name         = var.domain_name
  private_zone = false
}

resource "aws_acm_certificate" "app" {
  count = local.use_https ? 1 : 0

  domain_name       = local.app_fqdn
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# One name on the cert, so one validation record. count (known at plan time)
# instead of for_each over domain_validation_options, whose values come from AWS.
resource "aws_route53_record" "cert_validation" {
  count = local.use_https ? 1 : 0

  zone_id         = data.aws_route53_zone.this[0].zone_id
  name            = tolist(aws_acm_certificate.app[0].domain_validation_options)[0].resource_record_name
  type            = tolist(aws_acm_certificate.app[0].domain_validation_options)[0].resource_record_type
  records         = [tolist(aws_acm_certificate.app[0].domain_validation_options)[0].resource_record_value]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "app" {
  count = local.use_https ? 1 : 0

  certificate_arn         = aws_acm_certificate.app[0].arn
  validation_record_fqdns = [aws_route53_record.cert_validation[0].fqdn]
}

resource "aws_route53_record" "app" {
  count = local.use_https ? 1 : 0

  zone_id = data.aws_route53_zone.this[0].zone_id
  name    = local.app_fqdn
  type    = "A"

  alias {
    name                   = aws_lb.this.dns_name
    zone_id                = aws_lb.this.zone_id
    evaluate_target_health = true
  }
}
