Rpm-ostree Command
==================

* `Administrator HandBook <https://coreos.github.io/rpm-ostree/administrator-handbook/>`_

.. code-block:: shell

    rpm-ostree status
    rpm-ostree upgrade
    rpm-ostree rollback
    rpm-ostree deploy <version>
    rpm-ostree install <pkg>
    rpm-ostree uninstall <pkg>
    rpm-ostree install -A <pkg>
    rpm-ostree ex module enable cri-o:1.20
    rpm-ostree ex module install cri-o:1.20/default
    rpm-ostree rebase -b $branchname
    rpm-ostree override replace https://kojipkgs.fedoraproject.org//packages/podman/3.3.1/1.fc34/x86_64/podman-3.3.1-1.fc34.x86_64.rpm
    rpm-ostree ex apply-live --allow-replacement

其中上面的 `$branchname` 可能为如下选项(参见本仓库`ostree/fedora/atomic/pull.sh`)：

.. code-block:: text

    fedora/27/aarch64/atomic-host
    fedora/27/aarch64/testing/atomic-host
    fedora/27/aarch64/updates/atomic-host
    fedora/27/ppc64le/atomic-host
    fedora/27/ppc64le/testing/atomic-host
    fedora/27/ppc64le/updates/atomic-host
    fedora/27/x86_64/atomic-host
    fedora/27/x86_64/testing/atomic-host
    fedora/27/x86_64/updates/atomic-host


Compose
-------

* `Compose Server <https://coreos.github.io/rpm-ostree/compose-server/>`_

.. code-block:: shell

    rpm-ostree compose tree --unified-core --cachedir=cache --repo=./repo mainifest.yaml
