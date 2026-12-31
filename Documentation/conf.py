# SPDX-License-Identifier: GPL-2.0-only
# Configuration file for the Sphinx documentation builder.

"""
The Test Linux documentation build configuration file.
"""

import os
import sphinx
import sys

doc_dir = os.path.dirname(os.path.abspath(__file__))

project = 'The Test Linux Documentation'
# scripts/update-copyright need Copyright
copyright = 'Copyright (C) 2022-2026 Rong Tao'
copyright = copyright.split(maxsplit=1)[1]
author = 'Rong Tao'
version = release = '0.1.296'

html_favicon = "images/logo-penguin.svg"
html_logo = "images/logo-penguin.svg"
# Theme: alabaster, sphinx_rtd_theme, sphinx_rtd_dark_mode
html_theme = "sphinx_rtd_theme"

if html_theme in ["sphinx_rtd_theme", "sphinx_rtd_dark_mode"]:
    try:
        import sphinx_rtd_theme
    except ImportError:
        html_theme = "alabaster"

if html_theme == "alabaster":
    html_theme_options = {
        "description": version,
        "page_width": "65em",
        "sidebar_width": "15em",
        "fixed_sidebar": "true",
        "font_size": "inherit",
        "font_family": "serif",
    }

html_static_path = ["sphinx-static"]
html_css_files = [
    "custom.css",
]

# Support unicode and chinese
latex_engine = 'xelatex'
latex_elements = {
    'preamble': r'''
        \usepackage{ctex}
    ''',
    # Setting the maximum nesting depth of lists to 10 is usually sufficient.
    # If it is still wrong, it can be adjusted further.
    'maxlistdepth': '10',
}

latex_documents = [
    # set generate PDF name
    ('index', f'test-linux-v{version}.tex', project, author, 'manual', True)
]

extensions = [
    'sphinxcontrib.mermaid',
    'sphinxcontrib.rsvgconverter',
    'sphinx.ext.graphviz',
    # Install ImageMagick
    'sphinx.ext.imgconverter',
]

# Display
sys.stderr.write("Using %s theme\n" % html_theme)
