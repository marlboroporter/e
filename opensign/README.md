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
