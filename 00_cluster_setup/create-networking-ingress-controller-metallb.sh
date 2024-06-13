#!/usr/bin/env bash

# Define network fabric to deploy
# Valid values are flannel and calico.
export NETWORK_FABRIC="calico"

# Check if the variable has a valid value, otherwise exit
if [[ ${NETWORK_FABRIC} != "flannel" && ${NETWORK_FABRIC} != "calico" ]]; then
echo "Valid values are 'flannel' or 'calico'! \
You set ${NETWORK_FABRIC} as value which is invalid."
exit 1
fi

if [[ "${NETWORK_FABRIC}" == "calico" ]]; then
# Creating Calico and Tigera with custom pod address range
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.26.1/manifests/tigera-operator.yaml
curl -sL https://raw.githubusercontent.com/projectcalico/calico/v3.26.1/manifests/custom-resources.yaml -O
sed -i.bak 's,192.168.0.0/16,10.244.0.0/16,g' ./custom-resources.yaml
kubectl apply -f ./custom-resources.yaml && rm ./custom-resources.yaml*
echo 'Waiting 240 seconds to ensure Calico was started.'
sleep 240

elif [[ "${NETWORK_FABRIC}" == "flannel" ]]; then
# Flannel
kubectl apply -f https://github.com/flannel-io/flannel/releases/download/v0.22.2/kube-flannel.yml
echo 'Waiting 120 seconds to ensure Flannel was started.'
sleep 120
fi

# Deploy MetalLB
kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/v0.13.11/config/manifests/metallb-native.yaml
echo 'Waiting 120 seconds to ensure MetalLB was started.'
sleep 120

# Deploy NGINX ingress controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.9.4/deploy/static/provider/cloud/deploy.yaml
echo 'Waiting 120 seconds to ensure NGINX ingress controller was started.'
sleep 120

# Delete ValidatingWebhookConfiguration-s
kubectl delete -A ValidatingWebhookConfiguration metallb-webhook-configuration
kubectl delete -A ValidatingWebhookConfiguration ingress-nginx-admission
