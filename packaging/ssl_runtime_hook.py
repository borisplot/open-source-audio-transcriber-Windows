"""Make the bundled Python SSL trust-list path resolve in a one-file build."""

import os
import ssl
import sys


if getattr(sys, "frozen", False):
    # This Python runtime's ssl.py loads codex-rejected-cas.pem relative to
    # ssl.__file__. In a PyInstaller one-file app ssl.py lives in PYZ.pyz, so
    # point that lookup at the extraction directory where the PEM is bundled.
    ssl.__file__ = os.path.join(sys._MEIPASS, "ssl.py")
