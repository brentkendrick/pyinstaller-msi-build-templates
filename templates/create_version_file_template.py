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
    company_name="{{COMPANY_NAME}}",
    file_description="{{FILE_DESCRIPTION}}",
    legal_copyright="© {{COMPANY_NAME}} {{CURRENT_YEAR}}. All rights reserved.",
    original_filename="{{PROJECT_NAME}}.exe",
)
