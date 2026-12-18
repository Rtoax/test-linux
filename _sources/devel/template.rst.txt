.. SPDX-License-Identifier: GPL-2.0

===================
Test Linux Template
===================

Test Linux template is Makefile template, including serial of **.mk** Makefiles.
Those Makefile could be included in **Build.mk**, **Target.mk**.

For example **Build.mk**:

.. code-block:: Makefile

  include arch.mk

  $(info CPU_ARCH = ${CPU_ARCH})


Template of Test-Linux
----------------------

Store all template make files of test-linux.

In the test-linux project, all Makefiles in the template directory have the
`.mk` extension. The `.mk` extension better not be used in other directories.

Template Syntax
~~~~~~~~~~~~~~~

If you want to check if a feature or software exists, you need to set `HAVE_`
to either `n` or `y`, for example, in **cuda.mk** define `HAVE_CUDA=y` if cuda
was installed in your system.

`HAVE_` cannot be empty. For example, you cannot use `ifdef HAVE_CUDA` to
determine whether CUDA is installed.
