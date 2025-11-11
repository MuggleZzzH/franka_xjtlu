import os
import json
import subprocess

import polymetis

__version__ = ""

# Conda installed: Get version of conda pkg (assigned $GIT_DESCRIBE_NUMBER during build)
if "CONDA_PREFIX" in os.environ and os.environ["CONDA_PREFIX"] in polymetis.__file__:
    try:
        # Search conda pkgs for polymetis & extract version number
        result = subprocess.run(
            ["conda", "list", "--json"],
            capture_output=True,
            text=True,
            check=True
        )
        packages = json.loads(result.stdout)
        for pkg in packages:
            if pkg["name"] == "polymetis":
                __version__ = pkg["version"]
                break
    except Exception as e:
        print(f"Error retrieving conda version: {e}")

# Built locally: Retrieve git tag description of Polymetis source code
else:
    try:
        # Navigate to polymetis pkg dir, which should be within the git repo
        original_cwd = os.getcwd()
        os.chdir(os.path.dirname(polymetis.__file__))

        # Get git describe output
        result = subprocess.run(
            ["git", "describe", "--tags", "--always"],
            capture_output=True,
            text=True,
            check=True
        )
        version_string = result.stdout.strip()
        
        # Handle different git describe output formats
        if version_string:
            # Format: tag-N-gcommit (e.g., v0.1.0-5-g1234567)
            if "-" in version_string:
                version_items = version_string.split("-")
                if len(version_items) >= 3:
                    __version__ = f"{version_items[-2]}_{version_items[-1]}"
                else:
                    __version__ = version_string.replace("-", "_")
            # Format: exact tag (e.g., v0.1.0)
            else:
                __version__ = version_string.replace(".", "_")
        else:
            __version__ = "0.0.0"
            
        # Reset cwd
        os.chdir(original_cwd)
        
    except subprocess.CalledProcessError:
        print("Warning: Using default version.")
        __version__ = "0.0.0"
    except Exception as e:
        print(f"Error retrieving git version: {e}")
        __version__ = "0.0.0"

if not __version__:
    __version__ = "0.0.0"
    print("Warning: Could not determine Polymetis version. Using default version 0.0.0")
