# Cloud Resume ☁️

A personal resume site built and deployed on AWS, with Cloudflare in front — inspired by the [Cloud Resume Challenge](https://cloudresumechallenge.dev/).

## 🔗 Live Site

**[jessicaparadise.com](https://jessicaparadise.com)**

## Architecture

```
Site:     Cloudflare (DNS + proxy + security-headers Worker) → CloudFront (CDN + HTTPS) → S3 (static hosting)
Counter:  API Gateway → Lambda → DynamoDB
Deploy:   GitHub Actions → OIDC → S3 sync + CloudFront invalidation
IaC:      Terraform (deploy role + Cloudflare DNS) · Wrangler (Cloudflare Worker)
```

On every push to `main`, GitHub Actions signs in to AWS with OIDC, syncs the frontend to S3, and invalidates the CloudFront cache. No manual site deploys, and no AWS access keys stored in GitHub.

Cloudflare DNS records are managed with Terraform in `cloudflare/`, and the security-headers Worker is deployed with Wrangler from `workers/security-headers/`. Both are applied from the command line for now.

## Security

- **TLS:** Cloudflare SSL/TLS mode Full (strict), minimum TLS 1.2, Always Use HTTPS
- **HSTS:** 6 months, including subdomains
- **Security headers (Worker):** `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`, and a `Content-Security-Policy` in Report-Only mode
- **Less backend exposure:** the Worker strips `x-amz-*`, `via` and `x-cache` headers so responses don't reveal S3 or CloudFront details
- **Least privilege:** the GitHub OIDC deploy role is scoped to one bucket and one distribution, and the Terraform Cloudflare token can only edit DNS for this one zone

## Services Used

| Service | Purpose |
|---------|---------|
| **S3** | Static website hosting |
| **CloudFront** | CDN for HTTPS delivery and edge caching |
| **Cloudflare** | DNS and proxy in front of CloudFront (CNAME flattening at the root, www → root redirect rule), edge TLS and HSTS settings, Web Analytics |
| **Cloudflare Workers** | `security-headers` Worker that adds security headers and strips backend headers at the edge |
| **API Gateway + Lambda + DynamoDB** | Live visitor counter API |
| **IAM (OIDC)** | Short-lived credentials for the pipeline, scoped to one bucket and one distribution |
| **Terraform** | Least-privilege deploy role (`bootstrap/`) and Cloudflare DNS records (`cloudflare/`) |
| **GitHub Actions** | CI/CD pipeline — auto-deploys on push to `main` |

## Project Structure

```
cloud-resume-jp/
├── .github/workflows/          # CI/CD pipeline (GitHub OIDC, no stored keys)
├── bootstrap/                  # Terraform: least-privilege deploy role
├── cloudflare/                 # Terraform: Cloudflare DNS records (imported from the live zone)
├── frontend/                   # HTML, CSS — the resume itself
├── workers/security-headers/   # Cloudflare Worker: security headers at the edge
└── README.md
```

## What I Learned

- Configuring S3 bucket policies for static site hosting
- Setting up CloudFront distributions with custom SSL
- DNS management with Route 53, then moving DNS to Cloudflare and proxying the site through it
- Tracing a 525 error to the origin with `curl --resolve` and fixing it with a redirect rule
- Building a CI/CD pipeline with GitHub Actions that deploys to AWS on every commit
- Replacing long-lived access keys with GitHub OIDC and a least-privilege IAM role
- Bringing live Cloudflare DNS under Terraform with import blocks and generated config, with zero downtime
- Writing and deploying a Cloudflare Worker that hardens HTTP security headers at the edge
- Hardening TLS at the edge (Full strict, TLS 1.2 minimum, HSTS) and cleaning up stale ACM validation records
- The value of infrastructure automation — once the pipeline works, shipping is effortless

## About

Built by [Jessica Paradise](https://www.linkedin.com/in/jessicaparadise) as part of a hands-on cloud architecture portfolio while pursuing a B.S. in Computer Science at WGU. AWS Certified Solutions Architect – Associate and Developer – Associate.
