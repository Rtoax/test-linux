#!/bin/bash

# delete pod
# sudo kubectl delete pod  gpu-manager-daemonset-l5zzl -n kube-system
sudo kubectl delete -f tke-gpu-manager.yaml
sleep 1
sudo kubectl apply -f tke-gpu-manager.yaml
sleep 1
name=$(sudo kubectl get pod -n kube-system -o wide | grep ai-zs101-a02-19u | \
	grep gpu-manager- | awk '{print $1}')
sudo kubectl exec -it ${name} -n kube-system  -- bash
