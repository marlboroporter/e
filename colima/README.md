# colima

https://colima.run/

colima start --kubernetes
kubectl run caddy --image=caddy
kubectl get pods

kubectl create deployment local-web --image=nginx
kubectl get pods

# blocking 
kubectl port-forward deployment/local-web 8080:80

# service
kubectl expose deployment local-web --type=NodePort --port=80 --target-port=80
kubectl get service local-web
```
[Client]
   |
   |  HTTP request
   v
[Node IP]:<NodePort>   <-- NodePort assigned by Kubernetes (e.g. 30080)
   |
   | forwards to
   v
Service (type=NodePort)
   - port: 80
   - targetPort: 80
   |
   | forwards to
   v
Pod(s) backing deployment `local-web`
   - container port: 80
```

```
kubectl create deployment opensign --image=opensign/opensign
kubectl expose deployment opensign --type=NodePort --port=80 --target-port=80 --name=opensign-service

```


export HOST_URL=https://opensign.yourdomain.com && curl --remote-name-all https://raw.githubusercontent.com/OpenSignLabs/OpenSign/main/docker-compose.yml https://raw.githubusercontent.com/OpenSignLabs/OpenSign/main/Caddyfile https://raw.githubusercontent.com/OpenSignLabs/OpenSign/main/.env.local_dev && mv .env.local_dev .env.prod && docker compose up --force-recreate

export HOST_URL=localhost: && curl --remote-name-all https://raw.githubusercontent.com/OpenSignLabs/OpenSign/main/docker-compose.yml https://raw.githubusercontent.com/OpenSignLabs/OpenSign/main/Caddyfile https://raw.githubusercontent.com/OpenSignLabs/OpenSign/main/.env.local_dev && mv .env.local_dev .env.prod && docker compose up --force-recreate


## mongodb
```bash
docker run -d \
  --name mongodb \
  -p 27017:27017 \
  -e MONGO_INITDB_ROOT_USERNAME=admin \
  -e MONGO_INITDB_ROOT_PASSWORD=password \
  mongo:latest
  ```