#!/usr/bin/env bash

# Versions - modify them if needed

CALICO_VERSION="v3.31.3"
METALLB_VERSION="v0.15.3"
NGINX_INGRESS_VERSION="v1.14.3"

# Hic sunt dracones

# Creating Calico and Tigera with custom pod address range
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/${CALICO_VERSION}/manifests/operator-crds.yaml
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/${CALICO_VERSION}/manifests/tigera-operator.yaml
curl -sL https://raw.githubusercontent.com/projectcalico/calico/${CALICO_VERSION}/manifests/custom-resources.yaml -O
sed -i.bak 's,192.168.0.0/16,10.244.0.0/16,g' ./custom-resources.yaml
kubectl apply -f ./custom-resources.yaml && rm ./custom-resources.yaml*
echo 'Waiting 120 seconds to ensure Calico was started.'
sleep 120

# Deploy MetalLB
kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/${METALLB_VERSION}/config/manifests/metallb-native.yaml
echo 'Waiting 60 seconds to ensure MetalLB was started.'
sleep 60

# Deploy NGINX ingress controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-${NGINX_INGRESS_VERSION}/deploy/static/provider/cloud/deploy.yaml
echo 'Waiting 60 seconds to ensure NGINX ingress controller was started.'
sleep 60