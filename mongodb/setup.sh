install(){
    echo "install containered please"
}

colimaKubernetes(){
 kubectl apply -f mongodb-k8s.yaml

}

check(){
    echo "check containered please"
    kubectl get pods -n database
    kubectl get svc -n database
    kubectl logs -n database -l app=mongodb
}

access(){

    kubectl port-forward -n database svc/mongodb-service 27017:27017
    mongosh "mongodb://admin:password@localhost:27017"

}