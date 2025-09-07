# Build System Setup Guide

## Quick Setup for New Projects

### 1. Copy Required Files

Copy these files from the template repository to your new project:

```
your-project/
├── build_all.ps1                  # From template, customize placeholders
├── build_pyinstaller_exe.ps1      # Copy as-is (generic)
├── build_wix_msi.ps1              # Copy as-is (generic)
├── sign_executable.ps1            # Copy as-is (generic)
└── create_version_file.py          # From template, customize placeholders
```

**Note:** You'll also need to create your own `pyinstaller/main.spec` file based on your project structure.

### 2. Customize build_all.ps1

Replace these placeholders in the template:

- `{{PROJECT_NAME}}` → Your project identifier (e.g., "myapp")
- `{{COMPANY_NAME}}` → Your company name (e.g., "Your Company")
- `{{APPLICATION_NAME}}` → Display name (e.g., "My Application")
- `{{PROJECT_DISPLAY_NAME}}` → Display name for build script
- `{{PYINSTALLER_DIR}}` → PyInstaller directory (usually "pyinstaller")
- `{{SPEC_FILE}}` → Spec file name (usually "main.spec")

### 3. Customize create_version_file.py

Replace these placeholders in the template:

- `{{COMPANY_NAME}}` → Your company name (e.g., "Your Company")
- `{{FILE_DESCRIPTION}}` → Description of your application
- `{{PROJECT_NAME}}` → Your project identifier (same as above)
- `{{CURRENT_YEAR}}` → Current year (e.g., "2025")

Example customized version:

```python
import tomllib  # Use 'import tomli' if Python < 3.11
from pathlib import Path

import pyinstaller_versionfile


def get_version():
    """Read version directly from pyproject.toml"""
    pyproject_path = Path(__file__).parent / "pyproject.toml"
    with pyproject_path.open("rb") as f:
        data = tomllib.load(f)  # or tomli.load(f) if using tomli
    return data["project"]["version"]


__version__ = get_version()

pyinstaller_versionfile.create_versionfile(
    output_file="versionfile.txt",
    version=__version__,
    company_name="Your Company",
    file_description="Your application description",
    legal_copyright="© Your Company 2025. All rights reserved.",
    original_filename="myapp.exe",
)
```

### 4. Create PyInstaller Spec File

You'll need to create a `pyinstaller/main.spec` file manually based on your project structure. This file defines how PyInstaller should package your application.

**Key points to customize:**

- Set the correct entry point file path
- Add your framework's hidden imports (PySide6, tkinter, etc.)
- Include any resource directories in `datas`
- Include any required DLLs in `binaries`
- Set `console=False` for GUI apps, `console=True` for console apps
- Enable version file: `version='../versionfile.txt'`

Refer to the PyInstaller documentation or existing spec files for examples.

### 5. Test the Build

```powershell
# Basic build
.\build_all.ps1

# Skip dependency sync
.\build_all.ps1 -SkipSync

# Skip code signing
.\build_all.ps1 -SkipSigning

# Verbose output
.\build_all.ps1 -VerboseOutput
```

## Project-Specific Customizations

### For Different Frameworks

**PySide6/PyQt Projects:**

- Add PySide6 hidden imports to spec file
- Include Qt resource directories in datas
- Set console=False for GUI apps

**tkinter Projects:**

- Add 'tkinter' to hidden imports
- Usually simpler resource requirements
- Set console=False for GUI apps

**Console Applications:**

- Set console=True in spec file
- Usually fewer dependencies
- May not need MSI installer

### Dependencies

**UV Projects:**

- Keep the UV sync logic
- Ensure pyproject.toml exists

**Pip Projects:**

- Replace UV commands with pip install -r requirements.txt
- Ensure requirements.txt exists

**Conda Projects:**

- Replace with conda install commands
- May need environment activation

## Troubleshooting

### Common Issues

1. **Missing Dependencies**: Ensure hidden imports are correct for your framework
2. **Resource Files**: Add all required files to datas in spec file
3. **DLL Dependencies**: Add any required DLLs to binaries in spec file
4. **Signing Issues**: Ensure certificates are installed in Windows Certificate Store

### Framework-Specific Tips

**PySide6:**

- Runtime hooks may be needed for shiboken6
- Include Qt plugins directory if using advanced features

**tkinter:**

- Usually works out of the box
- May need tcl/tk files for some features

**Kivy:**

- Requires special PyInstaller hooks
- May need additional runtime hooks

## AI Agent Instructions

When setting up for a new project, ask your AI agent to:

1. **Review the project structure** and identify the main entry point
2. **Determine the GUI framework** (PySide6, tkinter, etc.)
3. **Customize the build_all.ps1** template with correct values
4. **Customize the create_version_file.py** template with company/project details
5. **Test the build process** and resolve any dependency issues
6. **Verify the MSI installer** works correctly on the target system

**Note:** The PyInstaller spec file (`pyinstaller/main.spec`) should be created manually for each project based on its specific requirements.

### Required Dependencies

Ensure your project has these dependencies for the build system:

```toml
# In pyproject.toml [project.optional-dependencies] or requirements
build = [
    "pyinstaller>=6.0",
    "pyinstaller-versionfile>=2.1.1",
]
```

Or in requirements.txt:

```
pyinstaller>=6.0
pyinstaller-versionfile>=2.1.1
```
