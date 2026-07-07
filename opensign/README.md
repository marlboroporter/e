```bash
❯     
kubectl create namespace docsign
kubectl apply -f opensign-k8s.yaml
namespace/docsign created
namespace/database unchanged
Warning: resource namespaces/docsign is missing the kubectl.kubernetes.io/last-applied-configuration annotation which is required by kubectl apply. kubectl apply should only be used on resources created declaratively by either kubectl create --save-config or kubectl apply. The missing annotation will be patched automatically.
namespace/docsign configured
deployment.apps/mongo created
service/mongo created
configmap/opensign-env created
configmap/caddyfile created
deployment.apps/opensign-server created
service/opensign-server created
deployment.apps/opensign-client created
service/opensign-client created
deployment.apps/caddy created
service/caddy created

```


```bash
# find service name and port, then:
kubectl port-forward svc/ 30001:<service-port> -n docsign
# then open http://localhost:30001 in your browser or:
curl -v http://localhost:30001/

```

## ai fix 

```bash
kubectl apply -f ~/.e/opensign/opensign-k8s.yaml
kubectl rollout restart deployment/caddy -n docsign
kubectl rollout status deployment/caddy -n docsign
kubectl logs -n docsign -l app=caddy --tail=200
curl -v http://localhost:30001/   # should now proxy correctly via NodePort -> 30001 -> caddy:3001 -> client
```


## set email server
jxhk wnfc tgmz uunt

# Edit and replace these values in opensign-k8s.yaml:

```yaml
SMTP_HOST: "smtp.gmail.com"
SMTP_PORT: "587"
SMTP_USER_EMAIL: "jli8000@gmail.com"
SMTP_PASS: "jxhk wnfc tgmz uunt"  # Your 16-char app password
```

```bash
kubectl apply -f opensign-k8s.yaml
kubectl rollout restart deployment/opensign-server -n docsign
kubectl logs -f deployment/opensign-server -n docsign | head -50
```

### query mongodb

```bash
kubectl exec -n database pod/mongo-6f655ffd7d-bn6sz -- mongosh --quiet --eval 'db.getMongo().getDBNames()'
```

### get mongodb collection names
```
kubectl exec -n database pod/mongo-6f655ffd7d-bn6sz -- mongosh --quiet --eval 'db = db.getSiblingDB("OpenSignDB"); printjson(db.getCollectionNames());'
```
```json
[
  'contracts_Document',
  'partners_Tenant',
  'partners_DataFiles',
  '_Session',
  '_Role',
  'contracts_Contactbook',
  'partners_TenantCredits',
  '_Idempotency',
  'contracts_Organizations',
  'contracts_Teams',
  'Migrationdb',
  '_User',
  'contracts_Template',
  '_SCHEMA',
  'Migration',
  'contracts_Users'
]
```

```bash 
# param: collection_name
kubectl exec -n database pod/mongo-6f655ffd7d-bn6sz -- mongosh --quiet --eval 'db = db.getSiblingDB("OpenSignDB"); function show(col){ try{ print("--- COLLECTION: "+col); db.getCollection(col).find().limit(5).forEach(doc=>{ if(doc.password) doc.password="***REDACTED***"; if(doc.authData) doc.authData="***REDACTED***"; printjson(doc) }) } catch(e){ print("ERROR: "+e) } } show("_User"); show("contracts_Template");'
```

For a landlord managing one or a few rental properties, self-hosting **OpenSign** is a great fit because you keep leases, tenant information, and signed documents on hardware you control. OpenSign officially supports self-hosting with Docker and provides deployment guides for custom domains, upgrades, and administration. ([OpenSign Docs][1])

# Recommended Architecture

```text
Internet
     │
Cloudflare DNS (optional)
     │
Router
     │
Reverse Proxy (Caddy / Nginx)
     │
OpenSign Docker Stack
 ├── OpenSign Frontend
 ├── Parse Server
 ├── MongoDB
 └── S3-compatible Storage (MinIO)
     │
Daily Backups
 ├── Database
 ├── Documents
 └── Config
```

---

# Hardware

For a small landlord (1–100 leases/year):

### Mini PC

* Intel N100 or better
* 16 GB RAM
* 512 GB SSD
* Ubuntu Server 24.04 LTS

Examples:

* Beelink S12
* Minisforum
* Dell Optiplex Micro

Power usage:

* 8–15W
* Runs 24/7 quietly

---

# Software Stack

Operating System

* Ubuntu Server 24.04

Containers

* Docker
* Docker Compose

Applications

* OpenSign
* MongoDB
* MinIO
* Caddy (recommended)
* Watchtower (optional automatic updates)

Official self-hosting uses Docker Compose and supports custom domains. ([OpenSign Docs][2])

---

# Network

Purchase a domain.

Example

```
myrentals.com
```

Create

```
sign.myrentals.com
```

Point DNS to your home IP.

If your ISP changes IP addresses frequently:

Use

* Cloudflare Tunnel
* Dynamic DNS

No need to expose every service to the Internet.

---

# SSL

Do **not** use HTTP.

Use

* Let's Encrypt
* Caddy automatic certificates

Your tenants should always see

```
https://sign.myrentals.com
```

---

# Storage

Do not store PDFs only inside MongoDB.

Use MinIO.

```
/storage

leases/

completed/

templates/

ids/

```

Advantages

* Easier backups
* Easier migration
* Better scalability

---

# Backup Strategy

Every night

MongoDB dump

↓

Compress

↓

Copy to

* NAS
* Backblaze B2
* Wasabi
* External SSD

Keep

* 30 daily
* 12 monthly
* 5 yearly

---

# Security

Enable

* MFA for admin
* Strong passwords
* Firewall
* Fail2Ban
* Automatic security updates

Never expose MongoDB directly.

Only expose

```
443
```

---

# Lease Workflow

## Step 1

Create a lease template.

Include fields

* Tenant Name
* Address
* Rent
* Deposit
* Start date
* End date
* Signature
* Initials

---

## Step 2

Upload PDF.

---

## Step 3

Assign signature locations.

```
Landlord

Tenant

Co-signer
```

---

## Step 4

Email the signing link.

Tenant receives

```
Click here to sign
```

---

## Step 5

Tenant signs

* Mouse
* Touch
* Typed signature

---

## Step 6

Receive notification

```
Lease Completed
```

---

## Step 7

Archive automatically

```
2026

    Smith/

        Lease.pdf

        CompletionCertificate.pdf

```

OpenSign supports multi-signer workflows, audit trails, and completion certificates for signed documents. ([Open Apps Pro][3])

---

# Additional Services Worth Running

On the same server

```
OpenSign
Nextcloud
Paperless-ngx
Vaultwarden
Homepage Dashboard
```

Nice workflow:

```
Tenant signs lease

↓

OpenSign webhook

↓

Paperless imports PDF

↓

Nextcloud sync

↓

Encrypted backup
```

---

# Email

Configure SMTP.

Good options

* Gmail App Password
* Amazon SES
* Mailgun
* SMTP2GO

This allows

* Signature requests
* Completion notices
* Reminders

---

# Reverse Proxy

Example

```
Internet

↓

Cloudflare

↓

Router

↓

Caddy

↓

OpenSign
```

Benefits

* HTTPS
* Automatic certificates
* Simple configuration

---

# Monitoring

Install

* Uptime Kuma
* Grafana
* Prometheus

Monitor

* Disk space
* RAM
* CPU
* SSL expiration
* Docker health

---

# Disaster Recovery

If server dies

Restore

1. Ubuntu
2. Docker
3. docker-compose
4. MongoDB backup
5. MinIO backup

Everything should return within about 30 minutes if backups are current.

---

# Estimated Cost

| Item        | Cost               |
| ----------- | ------------------ |
| Mini PC     | $180–250           |
| UPS         | $70–120            |
| Domain      | ~$15/year          |
| Electricity | ~$15–25/year       |
| OpenSign    | Free (self-hosted) |

---

# Legal Considerations

Electronic signatures are generally recognized for residential leases in many jurisdictions, but the rules vary by country, state, and sometimes by document type. Before relying exclusively on electronic signatures, verify the requirements where your rental property is located. Regardless of the platform you use, it's good practice to retain:

* The signed PDF.
* The audit trail/completion certificate.
* Records of when invitations were sent and completed.
* Backups of all signed documents.

---

## My recommended setup

* **Server:** Intel N100 mini PC (16 GB RAM, 512 GB SSD)
* **OS:** Ubuntu Server 24.04
* **Containers:** Docker Compose
* **Reverse proxy:** Caddy
* **Storage:** MinIO
* **Database:** MongoDB
* **Backups:** Nightly to Backblaze B2 or another off-site location
* **DNS:** Cloudflare
* **Monitoring:** Uptime Kuma
* **Document management:** Paperless-ngx

This setup is inexpensive to run, easy to maintain, and gives you full control over your lease documents while following OpenSign's supported self-hosting model. ([OpenSign Docs][1])

[1]: https://docs.opensignlabs.com/docs/self-host/intro/?utm_source=chatgpt.com "Self-Hosting OpenSign | OpenSign™"
[2]: https://docs.opensignlabs.com/docs/self-host/docker/run-locally/?utm_source=chatgpt.com "Self-host OpenSign™ with Docker on Linux/MacOS/Windows | OpenSign™"
[3]: https://openapps.pro/apps/opensign?utm_source=chatgpt.com "OpenSign: Free Open Source DocuSign Alternative for Docusign"



