# -*- mode: python ; coding: utf-8 -*-
import os
import sys
from PyInstaller.utils.hooks import collect_data_files

hidden_imports = [
    "pymupdf",
    "pptx",
    "lxml.etree",
    "lxml._elementpath",
    "PyQt6",
    "PyQt6.QtCore",
    "PyQt6.QtGui",
    "PyQt6.QtWidgets",
]
if sys.platform == "win32":
    hidden_imports += [
        "win32com",
        "win32com.client",
        "win32api",
        "win32con",
        "pythoncom",
        "pywintypes",
    ]

datas = [
    ("app_icon.ico", "."),
    ("app_icon.png", "."),
] + collect_data_files("pptx")

a = Analysis(
    ["triscreen_presenter.py"],
    pathex=[],
    binaries=[],
    datas=datas,
    hiddenimports=hidden_imports,
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
)
pyz = PYZ(a.pure)

build_mode = os.environ.get("BUILD_MODE", "onefile").lower()
if build_mode == "onedir":
    exe = EXE(
        pyz,
        a.scripts,
        [],
        exclude_binaries=True,
        name="TriScreen_Presenter_Dir",
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=False,
        console=False,
        disable_windowed_traceback=False,
        icon="app_icon.ico",
    )
    coll = COLLECT(
        exe,
        a.binaries,
        a.datas,
        strip=False,
        upx=False,
        name="TriScreen_Presenter_Dir",
    )
else:
    exe = EXE(
        pyz,
        a.scripts,
        a.binaries,
        a.datas,
        [],
        name="TriScreen_Presenter",
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=False,
        console=False,
        disable_windowed_traceback=False,
        icon="app_icon.ico",
    )
