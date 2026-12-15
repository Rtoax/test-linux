#!/bin/bash
# Copy this file to /etc/profile.d/
source /usr/local/Ascend/ascend-toolkit/set_env.sh
source /usr/local/Ascend/nnrt/set_env.sh
source /usr/local/Ascend/tfplugin/set_env.sh
export CPATH="/usr/include/hdf5/include/:/usr/include/hdf5/lib/"

export DDK_PATH=/usr/local/Ascend/ascend-toolkit/latest
export NPU_HOST_LIB=$DDK_PATH/runtime/lib64/stub

export PYTHONPATH=/usr/local/Ascend/ascend-toolkit/latest/tools/ms_fmk_transplt/torch_npu_bridge:$PYTHONPATH
