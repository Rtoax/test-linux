ignition
========

Ignition 是 Fedora CoreOS 和 RHEL CoreOS 在 initramfs 期间用来操作磁盘的实用程序。这包括对磁盘进行分区、格式化分区、写入文件（常规文件、systemd 单元等）和配置用户。

和 cloudinit, kickstart 功能相似, 一个示例来自 fedora-coreos-config: overlay.d/05core/usr/lib/dracut/modules.d/40ignition-conf/00-core.ign.


Ignition 在 OpenShift 容器平台集群的 RHCOS 机器上的步骤
-------------------------------------------------------

1. 机器获取到 ignition 配置文件：控制平面机器从bootstrap 机器上获取配置文件，工作机器从控制平面机器获取这个ignition配置文件；
2. Ignition创建磁盘分区，文件系统，文件夹和链接。它支持 RAID 数组，但是不支持 LVM 卷；
3. Ignition挂载 intiramfs 中的根文件系统到 /sysroot；
4. Ignition配置所有定义的文件系统，并且在启动阶段挂载他们；
5. Ignition运行systemd临时文件，来填入 /var 中需要的文件；
6. Ignition运行Ignition配置文件，创建用户，systemd的unit文件和其他配置文件；
7. Ignition卸载所有 intiramfs 中的永久的系统；
8. Ignition开启 init 进程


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

- https://coreos.github.io/ignition
