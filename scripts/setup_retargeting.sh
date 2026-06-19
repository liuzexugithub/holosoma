# # Exit on error, and print commands
# set -ex

# SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
# ROOT_DIR=$(dirname "$SCRIPT_DIR")

# # Use CONDA_ENV_NAME if provided, otherwise default to "hssim"
# CONDA_ENV_NAME=${CONDA_ENV_NAME:-lzx_hsretargeting}
# echo "conda environment name is set to: $CONDA_ENV_NAME"

# # Create overall workspace
# source ${SCRIPT_DIR}/source_common.sh

# ENV_ROOT=$CONDA_ROOT/envs/$CONDA_ENV_NAME
# SENTINEL_FILE=${WORKSPACE_DIR}/.env_setup_retargeting_$CONDA_ENV_NAME
# echo "SENTINEL_FILE: $SENTINEL_FILE"

# mkdir -p $WORKSPACE_DIR

# if [[ ! -f $SENTINEL_FILE ]]; then
#   # Install miniconda
#   if [[ ! -d $CONDA_ROOT ]]; then
#     mkdir -p $CONDA_ROOT

#     # Detect OS and arch
#     OS_NAME="$(uname -s)"
#     ARCH_NAME="$(uname -m)"

#     # Decide installer name based on OS/arch
#     if [[ "$OS_NAME" == "Linux" ]]; then
#       MINICONDA_INSTALLER="Miniconda3-latest-Linux-x86_64.sh"
#     elif [[ "$OS_NAME" == "Darwin" ]]; then
#       if [[ "$ARCH_NAME" == "arm64" ]]; then
#         # Apple Silicon
#         MINICONDA_INSTALLER="Miniconda3-latest-MacOSX-arm64.sh"
#       else
#         # Intel Mac
#         MINICONDA_INSTALLER="Miniconda3-latest-MacOSX-x86_64.sh"
#       fi
#     else
#       echo "Unsupported OS: $OS_NAME"
#       exit 1
#     fi

#     curl "https://repo.anaconda.com/miniconda/${MINICONDA_INSTALLER}" -o "$CONDA_ROOT/miniconda.sh"
#     bash $CONDA_ROOT/miniconda.sh -b -u -p $CONDA_ROOT
#     rm $CONDA_ROOT/miniconda.sh
#   fi

#   # Create the conda environment
#   if [[ ! -d $ENV_ROOT ]]; then
#     $CONDA_ROOT/bin/conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main
#     $CONDA_ROOT/bin/conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r
#     $CONDA_ROOT/bin/conda install -y mamba -c conda-forge -n base
#     MAMBA_ROOT_PREFIX=$CONDA_ROOT $CONDA_ROOT/bin/mamba create -y -n $CONDA_ENV_NAME python=3.11 -c conda-forge --override-channels
#   fi

#   source $CONDA_ROOT/bin/activate $CONDA_ENV_NAME

#   # Install holosoma_retargeting
#   pip install -U pip
#   pip install -e $ROOT_DIR/src/holosoma_retargeting
#   touch $SENTINEL_FILE
# fi

# Exit on error, and print commands
set -ex

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
ROOT_DIR=$(dirname "$SCRIPT_DIR")

# Use CONDA_ENV_NAME if provided, otherwise default to "hssim"
CONDA_ENV_NAME=${CONDA_ENV_NAME:-lzx_hsretargeting}
echo "conda environment name is set to: $CONDA_ENV_NAME"

# Use system conda - DO NOT source source_common.sh
if ! command -v conda &> /dev/null; then
    echo "Error: conda not found. Please install conda first."
    exit 1
fi

# Get system conda root directory
if [[ -z "$CONDA_PREFIX" ]]; then
    CONDA_ROOT=$(dirname $(dirname $(which conda)))
else
    CONDA_ROOT=$(dirname $(dirname "$CONDA_PREFIX"))
fi

WORKSPACE_DIR=${HOME}/.holosoma_deps
ENV_ROOT=$CONDA_ROOT/envs/$CONDA_ENV_NAME
SENTINEL_FILE=${WORKSPACE_DIR}/.env_setup_retargeting_$CONDA_ENV_NAME
echo "SENTINEL_FILE: $SENTINEL_FILE"

mkdir -p $WORKSPACE_DIR

if [[ ! -f $SENTINEL_FILE ]]; then
  # Skip miniconda installation, use existing conda
  
  # Create the conda environment if it doesn't exist
  if [[ ! -d $ENV_ROOT ]]; then
    conda create -y -n $CONDA_ENV_NAME python=3.11
  fi

  # Install holosoma_retargeting
  conda run -n $CONDA_ENV_NAME pip install -U pip
  conda run -n $CONDA_ENV_NAME pip install -e $ROOT_DIR/src/holosoma_retargeting
  
  touch $SENTINEL_FILE
fi
