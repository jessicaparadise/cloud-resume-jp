locals {
  zone_id           = "2e3a42e794dfbd9770f5204d06a1b93a"
  cloudfront_domain = "d22yzr97liciey.cloudfront.net"
}

# Root domain -> CloudFront, proxied through Cloudflare
resource "cloudflare_dns_record" "site_root" {
  zone_id                 = local.zone_id
  name                    = "jessicaparadise.com"
  type                    = "CNAME"
  content                 = local.cloudfront_domain
  proxied                 = true
  ttl                     = 1
  include_shadow_metadata = false
  tags                    = []
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
}

# www -> CloudFront, proxied through Cloudflare
resource "cloudflare_dns_record" "site_www" {
  zone_id                 = local.zone_id
  name                    = "www.jessicaparadise.com"
  type                    = "CNAME"
  content                 = local.cloudfront_domain
  proxied                 = true
  ttl                     = 1
  include_shadow_metadata = false
  tags                    = []
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
}

# ACM certificate validation - must stay unproxied so AWS can renew the cert
resource "cloudflare_dns_record" "acm_validation" {
  zone_id                 = local.zone_id
  name                    = "_c9c3ab06c871101cc6e28bcc073512e6.jessicaparadise.com"
  type                    = "CNAME"
  content                 = "_fe651a5b9ef34131ed01f3fc3e3492e5.jkddzztszm.acm-validations.aws"
  proxied                 = false
  ttl                     = 1
  include_shadow_metadata = false
  tags                    = []
  settings = {
    flatten_cname = false
    ipv4_only     = false
    ipv6_only     = false
  }
}
