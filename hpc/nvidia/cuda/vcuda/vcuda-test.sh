#!/bin/bash

sudo kubectl apply -f vcuda-test.yaml
sudo kubectl describe resourcequotas vcuda-test-pod
sudo kubectl exec -it vcuda-test-pod  -- bash
