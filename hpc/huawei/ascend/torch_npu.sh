#!/bin/bash

python3 -c "import torch;import torch_npu;print(torch_npu.npu.is_available())"
python3 -c "import torch;import torch_npu; a = torch.randn(3, 4).npu(); print(a + a);"
