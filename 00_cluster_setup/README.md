# Cluster setup
## Vanilla (self-hosted) cluster
If you have already created the cluster (as per the main README), please execute the following steps on the control-plane node to "finalize" the setup.
If not, create the cluster as mentioned in the main README.

### Clone the repo locally
The recommended method is to log in to the control plane node of the freshly created cluster and clone this repository from there. Git is installed on all nodes during cluster creation so that won't be an issue.
- Navigate to shared folder /vagrant
- Clone this repo there via the usual `git clone` method

### Install networking, ingress controller and MetalLB
Use the provided script `create-networking-ingress-controller-metallb.sh` for this.

### Create MetalLB advertisements and IP pools
**If necessary**, modify the predefined IP address pools in the provided manifest file `create-metallb-advertisements.yaml` to avoid collision with your home network's internal IP range. \
Afterwards just apply the provided manifest with kubectl.
```
kubectl apply -f create-metallb-advertisements.yaml
```

### Install Metrics server (not necessary, do it only if you need the Metrics API eg. for kubectl top)
```
kubectl apply -f metrics-server-components.yaml
```

## Cloud-hosted solution (AWS, GCP, Azure and so on)
If you prefer a cloud-hosted k8s service, the sole customization step should be to install an ingress controller. These clusters already have networking fabric installed and enabled (Calico). \
The software-defined loadbalancers will take care of the assignment of external IP-s and configuration of routing.
### Install NGINX ingress controller
```
export NGINX_INGRESS_VERSION="v1.14.3"
# Deploy NGINX ingress controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-${NGINX_INGRESS_VERSION}/deploy/static/provider/cloud/deploy.yaml
```