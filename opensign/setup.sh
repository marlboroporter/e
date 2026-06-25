install(){
    echo "install containered please"

}

kubernetes(){
    kubectl create deployment opensign --image=opensign/opensign
    kubectl expose deployment opensign --type=NodePort --port=80 --target-port=80 --name=opensign-service

}