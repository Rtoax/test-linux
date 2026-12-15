#!/bin/bash

pip3 install \
	--index-url http://10.253.12.71/mirrors/whl-packages/ \
	--trusted-host 10.253.12.71 \
	http://10.253.12.71/mirrors/whl-packages/psutil/psutil-5.8.0.tar.gz \
	http://10.253.12.71/mirrors/whl-packages/mindspore/mindspore-2.2.11-cp39-cp39-linux_$(uname -m).whl
