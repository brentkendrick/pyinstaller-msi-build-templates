# Changelog

All notable changes to the PyInstaller MSI Build Templates will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-09-07

### Added

- Initial release of modular PyInstaller MSI Build Templates
- Generic PyInstaller build script with cleanup and signing
- Generic WiX MSI generator with hierarchical directory preservation
- Reusable code signing utility for executables and MSI files
- Template-based project customization with placeholder replacement
- Automated installation script with interactive setup
- Comprehensive documentation and setup guide
- Support for PySide6, tkinter, and console applications
- Per-user MSI installation (no admin privileges required)
- Unique UpgradeCode generation to prevent installer conflicts
- Cross-project compatibility and easy customization

### Features

- **Modular Architecture**: Separate scripts for PyInstaller, WiX, and signing
- **Professional MSI Generation**: Proper versioning, metadata, and shortcuts
- **Code Signing Integration**: Automatic certificate discovery and timestamping
- **Template System**: Easy placeholder replacement for new projects
- **Comprehensive Error Handling**: Detailed logging and user feedback
- **AI Agent Compatibility**: Designed for AI-assisted development workflows

### Documentation

- Complete README with quick start guide
- Detailed setup guide with troubleshooting tips
- Framework-specific customization instructions
- AI agent integration prompts and examples

### Tested Compatibility

- Windows 10/11 with PowerShell 5.1+ and PowerShell Core 7+
- Python 3.12+ projects with various GUI frameworks
- WiX Toolset v6 for MSI generation
- UV and pip dependency management
- Windows Certificate Store code signing

---

## Development History

This build system was originally developed for the FP-Bio File Converter project and has been generalized for reuse across multiple Python projects. The modular design emerged from lessons learned building complex PySide6 applications with extensive dependencies.

### Key Innovations

- **Hierarchical Directory Preservation**: Critical for PySide6 plugin loading
- **Fragment/ComponentGroup XML Pattern**: Resolves WiX component reference issues
- **Per-User Installation**: Eliminates admin privilege requirements
- **Unique UpgradeCode Generation**: Prevents installer conflicts between projects
- **Template-Based Customization**: Enables easy adaptation to new projects
