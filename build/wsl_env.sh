# Sourced by the other scripts: tool paths and a self-contained Conan home.
T="$HOME/xrpburn/tools"
export PATH="$T/cmake/bin:$T/conan/bin:$T/conan:$T/bin:$PATH"
export CONAN_HOME="$HOME/xrpburn/conan-home"
# The git clone of the repository, checked out at the commit to build.
SRC_WIN="${SRC_WIN:?set SRC_WIN to the path of the clone}"
SRC="$HOME/xrpburn/rippled"
BUILD="$SRC/.build"
# The WSL copy has no .git folder, so the version cannot be derived from the commit.
# From commit dd183c5 on, builds of the amendment carry that commit in their version.
export FORCE_XRPLD_VERSION="0.0.0-dev+dd183c5"
