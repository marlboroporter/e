install(){
    echo "install containered please"

}

kubernetes(){
    kubectl create namespace docsign
    kubectl apply -f opensign-k8s.yaml
}