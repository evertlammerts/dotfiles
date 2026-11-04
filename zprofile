# macOS path_helper in /etc/zprofile moves the system directories to the front
# of PATH in login shells, after ~/.zshenv ran.
path=($dotfiles_path $path)

# Setting PATH for Python 3.15
# The original version is saved in .zprofile.pysave
PATH="/Library/Frameworks/Python.framework/Versions/3.15/bin:${PATH}"
export PATH
