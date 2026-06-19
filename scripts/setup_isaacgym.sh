# # Exit on error, and print commands
# set -ex

# SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
# ROOT_DIR=$(dirname "$SCRIPT_DIR")

# # Use CONDA_ENV_NAME if provided, otherwise default to "hsgym"
# CONDA_ENV_NAME=${CONDA_ENV_NAME:-hsgym}
# echo "conda environment name is set to: $CONDA_ENV_NAME"
# # Create overall workspace
# source ${SCRIPT_DIR}/source_common.sh
# ENV_ROOT=$CONDA_ROOT/envs/$CONDA_ENV_NAME
# SENTINEL_FILE=${WORKSPACE_DIR}/.env_setup_finished_$CONDA_ENV_NAME

# mkdir -p $WORKSPACE_DIR

# if [[ ! -f $SENTINEL_FILE ]]; then
#   # Install miniconda
#   if [[ ! -d $CONDA_ROOT ]]; then
#     mkdir -p $CONDA_ROOT
#     curl https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -o $CONDA_ROOT/miniconda.sh
#     bash $CONDA_ROOT/miniconda.sh -b -u -p $CONDA_ROOT
#     rm $CONDA_ROOT/miniconda.sh
#   fi

#   # Create the conda environment
#   if [[ ! -d $ENV_ROOT ]]; then
#     $CONDA_ROOT/bin/conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main
#     $CONDA_ROOT/bin/conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r
#     $CONDA_ROOT/bin/conda install -y mamba -c conda-forge -n base
#     MAMBA_ROOT_PREFIX=$CONDA_ROOT $CONDA_ROOT/bin/mamba create -y -n $CONDA_ENV_NAME python=3.8 -c conda-forge --override-channels
#   fi

#   source $CONDA_ROOT/bin/activate $CONDA_ENV_NAME

#   # Install libstdcxx-ng to fix the error: `version `GLIBCXX_3.4.32' not found` on Ubuntu 24.04
#   conda install -c conda-forge -y libstdcxx-ng

#   # Install ffmpeg for video encoding
#   conda install -c conda-forge -y ffmpeg
#   conda install -c conda-forge -y libiconv

#   # Install Isaac Gym
#   if [[ ! -d $WORKSPACE_DIR/isaacgym ]]; then
#     wget https://developer.nvidia.com/isaac-gym-preview-4 -O $WORKSPACE_DIR/IsaacGym_Preview_4_Package.tar.gz
#     tar -xzf $WORKSPACE_DIR/IsaacGym_Preview_4_Package.tar.gz -C $WORKSPACE_DIR
#   fi
#   cd $WORKSPACE_DIR/isaacgym/python
#   $ENV_ROOT/bin/pip install -e .

#   # Install Holosoma
#   pip install -U pip
#   pip install -e $ROOT_DIR/src/holosoma[unitree,booster]
#   touch $SENTINEL_FILE
# fi

# Exit on error, and print commands
set -ex

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
ROOT_DIR=$(dirname "$SCRIPT_DIR")

# Use your existing conda environment name
CONDA_ENV_NAME=lzx_hsisaacgym
echo "Using existing conda environment: $CONDA_ENV_NAME"

# Source common configuration
source ${SCRIPT_DIR}/source_common.sh

# Create workspace directory
mkdir -p $WORKSPACE_DIR

# Sentinel file to track if setup is already done
SENTINEL_FILE=${WORKSPACE_DIR}/.env_setup_finished_${CONDA_ENV_NAME}_custom

# Check if conda is available and environment exists
if ! command -v conda &> /dev/null; then
    echo "Error: conda is not available. Please install Miniconda or Anaconda first."
    exit 1
fi

# Check if the target conda environment exists
if ! conda info --envs | grep -q "^$CONDA_ENV_NAME\s"; then
    echo "Error: Conda environment '$CONDA_ENV_NAME' does not exist."
    echo "Please create it first using: conda create -n $CONDA_ENV_NAME python=3.8"
    exit 1
fi

if [[ ! -f $SENTINEL_FILE ]]; then
    # Activate the conda environment
    # Note: In bash script, we need to use conda activate properly
    eval "$(conda shell.bash hook)"
    conda activate $CONDA_ENV_NAME
    
    # Check Python version in the environment
    PYTHON_VERSION=$(python -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')")
    echo "Python version in $CONDA_ENV_NAME: $PYTHON_VERSION"
    
    # Install required packages for Ubuntu 24.04 compatibility
    echo "Installing compatibility packages for Ubuntu 24.04..."
    conda install -c conda-forge -y libstdcxx-ng
    
    # Install multimedia libraries
    echo "Installing multimedia libraries..."
    conda install -c conda-forge -y ffmpeg libiconv
    
    # Update pip
    pip install -U pip
    
    # Install Isaac Gym
    if [[ ! -d $WORKSPACE_DIR/isaacgym ]]; then
        echo "Downloading IsaacGym Preview 4..."
        # Check if the file already exists
        if [[ ! -f $WORKSPACE_DIR/IsaacGym_Preview_4_Package.tar.gz ]]; then
            wget https://developer.nvidia.com/isaac-gym-preview-4 -O $WORKSPACE_DIR/IsaacGym_Preview_4_Package.tar.gz
        fi
        
        echo "Extracting IsaacGym..."
        tar -xzf $WORKSPACE_DIR/IsaacGym_Preview_4_Package.tar.gz -C $WORKSPACE_DIR
    fi
    
    # Install Isaac Gym Python package
    if [[ -d $WORKSPACE_DIR/isaacgym/python ]]; then
        echo "Installing Isaac Gym Python package..."
        cd $WORKSPACE_DIR/isaacgym/python
        pip install -e .
    else
        echo "Error: IsaacGym Python directory not found at $WORKSPACE_DIR/isaacgym/python"
        echo "Please check the extraction or download of IsaacGym"
        exit 1
    fi
    
    # Install Holosoma from the source directory
    if [[ -d $ROOT_DIR/src/holosoma ]]; then
        echo "Installing Holosoma..."
        pip install -e $ROOT_DIR/src/holosoma[unitree,booster]
    else
        echo "Warning: Holosoma source directory not found at $ROOT_DIR/src/holosoma"
        echo "Skipping Holosoma installation..."
    fi
    
    # Create sentinel file to mark setup as complete
    touch $SENTINEL_FILE
    echo "Setup completed successfully for environment: $CONDA_ENV_NAME"
    
    # Deactivate environment
    conda deactivate
else
    echo "Setup already completed for environment: $CONDA_ENV_NAME"
    echo "Sentinel file exists: $SENTINEL_FILE"
    echo "To force reinstallation, remove this file and run the script again."
fi

echo "=========================================="
echo "Setup Summary:"
echo "  - Conda Environment: $CONDA_ENV_NAME"
echo "  - Workspace: $WORKSPACE_DIR"
echo "  - IsaacGym: $WORKSPACE_DIR/isaacgym"
echo "  - Holosoma: $ROOT_DIR/src/holosoma"
echo "=========================================="