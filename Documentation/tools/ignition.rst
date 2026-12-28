ignition
========

Boot Arguments Params
---------------------

- ignition.firstboot ignition.platform.id=metal
- ignition.firstboot ignition.platform.id=openstack

安装完成后，`ignition.firstboot` 参数会被删除，`ignition.platform.id=metal` 仍旧存在。(如CeaOS/FedoraCoreOS)

.. code-block:: shell

    # 修改 /etc/default/grub
    #  変更前
    GRUB_CMDLINE_LINUX="crashkernel=auto rhgb quiet"
    #  変更後
    GRUB_CMDLINE_LINUX="crashkernel=auto ignition.firstboot ignition.platform.id=openstack"

然后重新生成`grub.cfg`：


.. code-block:: shell

    $ sudo grub2-mkconfig -o /boot/grub2/grub.cfg


# 检测 ignition 文件语法

.. code-block:: shell

    $ ignition-validate examples/config.ign


为 VM 添加 ignition configdrive
-------------------------------

通过 ISO
~~~~~~~~

制作 ignition ISO(制作方法见`configdrive.sh`)，然后添加到 VM 的 XML 配置中

.. code-block:: xml

    <disk type='file' device='cdrom'>
      <driver name='qemu' type='raw'/>
      <source file='/var/lib/libvirt/images/cidata.iso'/>
      <target dev='sda' bus='scsi'/>
      <readonly/>
      <address type='drive' controller='0' bus='0' target='0' unit='0'/>
    </disk>


通过 qemu_fw_cfg
~~~~~~~~~~~~~~~~

这种方式只能适用于`ignition.platform=qemu`

.. code-block:: xml

    <domain type='kvm' xmlns:qemu='http://libvirt.org/schemas/domain/qemu/1.0'>
    ...
      <qemu:commandline>
        <qemu:arg value='-fw_cfg'/>
        <qemu:arg value='name=opt/com.coreos/config,file=/var/lib/libvirt/config.ign'/>
      </qemu:commandline>
    ...
    </domain>

> 注意，需要将`<domain type='kvm'>`替换。


杂项
----

- 可以手动编写 ignition 配置；
- 可以通过 butane 工具将 yaml 文件转化为 ignition(json)；


Links
-----

- https://coreos.github.io/ignition/
