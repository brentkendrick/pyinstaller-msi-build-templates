# PyInstaller MSI Build Templates

A comprehensive, modular build system for creating professional Windows installers from Python applications. Supports PySide6, tkinter, console applications, and more.

## 🚀 Features

- **Modular Architecture**: Reusable components for PyInstaller, WiX MSI, and code signing
- **Professional MSI Installers**: Per-user installation, proper versioning, digital signatures
- **Cross-Framework Support**: Works with PySide6, tkinter, console apps, and other Python frameworks
- **Easy Customization**: Template-based setup with clear placeholder replacement
- **Comprehensive Documentation**: Detailed setup guide and troubleshooting tips

## 📦 What's Included

### Generic Scripts (copy as-is)

- **`build_pyinstaller_exe.ps1`** - Generic PyInstaller build with cleanup and signing
- **`build_wix_msi.ps1`** - Generic WiX MSI generator with hierarchical directory preservation
- **`sign_executable.ps1`** - Reusable code signing utility for executables and MSI files

### Template Files (customize for each project)

- **`build_all_template.ps1`** - Project orchestrator template
- **`create_version_file_template.py`** - Version file generator template
- **`setup-guide.md`** - Complete setup and customization guide

## ⚡ Quick Start

### Option 1: Automated Installation (Recommended)

1. **Clone this repository:**

   ```powershell
   git clone https://github.com/brentkendrick/pyinstaller-msi-build-templates.git
   cd python-build-system-templates
   ```

2. **Install to your project:**

   ```powershell
   .\install-build-system.ps1 -DestinationPath "C:\path\to\your\project"
   ```

3. **Follow the interactive setup** to customize templates automatically

4. **Create your PyInstaller spec file** manually based on your project structure

5. **Test the build:**
   ```powershell
   cd "C:\path\to\your\project"
   .\build_all.ps1
   ```

### Option 2: Manual Installation

1. **Copy generic scripts to your project:**

   ```powershell
   Copy-Item -Path "scripts\*" -Destination "C:\path\to\your\project\"
   ```

2. **Copy and rename templates:**

   ```powershell
   Copy-Item -Path "templates\build_all_template.ps1" -Destination "C:\path\to\your\project\build_all.ps1"
   Copy-Item -Path "templates\create_version_file_template.py" -Destination "C:\path\to\your\project\create_version_file.py"
   ```

3. **Customize placeholders** in the copied files (see setup guide for details)

## 🔧 Template Placeholders

When customizing templates, replace these placeholders:

| Placeholder            | Example              | Description                          |
| ---------------------- | -------------------- | ------------------------------------ |
| `{{PROJECT_NAME}}`     | `myapp`              | Project identifier (for filenames)   |
| `{{COMPANY_NAME}}`     | `My Company`         | Company name (for MSI and copyright) |
| `{{APPLICATION_NAME}}` | `My Application`     | Display name (for MSI and shortcuts) |
| `{{FILE_DESCRIPTION}}` | `My app description` | Application description              |
| `{{CURRENT_YEAR}}`     | `2025`               | Current year (for copyright)         |
| `{{PYINSTALLER_DIR}}`  | `pyinstaller`        | PyInstaller directory name           |
| `{{SPEC_FILE}}`        | `main.spec`          | PyInstaller spec filename            |

## 📋 Prerequisites

### System Requirements

- **Windows 10/11** (WiX MSI generation is Windows-specific)
- **PowerShell 5.1+** or **PowerShell Core 7+**
- **Python 3.12+** with your project dependencies

### Required Tools

- **UV** (recommended) or **pip** for dependency management
- **WiX Toolset v6**: `dotnet tool install --global wix`
- **Windows SDK** (for signtool.exe) - optional for code signing

### Python Dependencies

Add to your `pyproject.toml` or `requirements.txt`:

```
pyinstaller>=6.0
pyinstaller-versionfile>=2.1.1
```

## 🎯 Supported Project Types

- **PySide6/PyQt Applications** - Full GUI support with proper resource bundling
- **tkinter Applications** - Built-in Python GUI framework
- **Console Applications** - Command-line tools and utilities
- **Mixed Applications** - GUI + console components

## 🛠️ Build System Components

### 1. PyInstaller Build (`build_pyinstaller_exe.ps1`)

- Automatic cleanup of build/dist directories
- Conditional code signing with certificate detection
- Comprehensive error handling and logging
- UV/pip integration for dependency management

### 2. WiX MSI Generation (`build_wix_msi.ps1`)

- Hierarchical directory structure preservation (critical for PySide6)
- Per-user installation (no admin privileges required)
- Unique UpgradeCode generation (prevents installer conflicts)
- Professional metadata and shortcuts

### 3. Code Signing (`sign_executable.ps1`)

- Automatic certificate discovery from Windows Certificate Store
- Timestamping for long-term validity
- Support for both executables and MSI files
- Graceful handling of missing certificates

### 4. Build Orchestration (`build_all.ps1`)

- Coordinates all build steps with proper error handling
- Flexible parameter system with skip options
- Consistent logging and status reporting
- Integration with version file generation

## 📚 Documentation

- **[Complete Setup Guide](templates/setup-guide.md)** - Detailed instructions and troubleshooting
- **[Framework-Specific Tips](templates/setup-guide.md#project-specific-customizations)** - PySide6, tkinter, console app specifics
- **[AI Agent Integration](templates/setup-guide.md#ai-agent-instructions)** - Prompts for AI-assisted setup

## 🤖 AI Agent Integration

This build system is designed to work seamlessly with AI coding assistants. Use this prompt for quick setup:

```
I'm setting up the modular build system for my new Python project. Please help me:

1. **Project Details:**
   - Project name: [your-project-name]
   - Company: [your-company]
   - Main Python file: [src/main.py]
   - GUI Framework: [PySide6/tkinter/console]
   - Dependencies: [uv/pip/conda]

2. **Tasks:**
   - Customize build_all.ps1 by replacing all {{PLACEHOLDER}} values
   - Customize create_version_file.py with project details
   - Suggest any project-specific optimizations

3. **Expected Output:**
   - Working PyInstaller executable
   - Signed MSI installer
   - Clear build process documentation
```

## 🔍 Example Build Output

Successful builds produce:

- **PyInstaller Executable**: `pyinstaller\dist\yourapp\yourapp.exe` (~10-20 MB)
- **MSI Installer**: `yourapp-installer.msi` (~50-200 MB depending on dependencies)
- **Both files digitally signed** (if certificates are available)

## 🆘 Support & Troubleshooting

### Common Issues

1. **PySide6 Import Errors**: Ensure hierarchical directory structure is preserved in MSI
2. **Missing Dependencies**: Add framework-specific hidden imports to PyInstaller spec
3. **Code Signing Failures**: Check certificate installation in Windows Certificate Store
4. **Admin Privileges Error**: Verify MSI is configured for per-user installation

### Getting Help

- Check the [setup guide](templates/setup-guide.md) for detailed troubleshooting
- Review framework-specific sections for your GUI library
- Ensure all prerequisites are properly installed

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit issues, feature requests, or pull requests.

## ⭐ Acknowledgments

- Built for professional Python application deployment on Windows
- Designed for maximum reusability across different project types
- Optimized for AI-assisted development workflows
- Battle-tested with PySide6 applications and complex dependency chains
