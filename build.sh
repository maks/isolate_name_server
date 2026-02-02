#!/bin/sh

# Build the native code for Linux or macOS
cd native || exit

# Clean up previous build artifacts
rm -f *.o *.so *.dylib 2>/dev/null

if [ -z "$DART_HOME" ]; then
    echo "Error: DART_HOME environment variable is not set"
    echo "Set it to your Dart SDK path, e.g.:"
    echo "  export DART_HOME=/path/to/dart-sdk"
    exit 1
fi

echo "Dart SDK installed in $DART_HOME"
echo "DL include: $DART_HOME/include/dart_api_dl.c"

# Compile object files
gcc -c -Wall -Werror -fPIC -I "$DART_HOME/include/" isolate_name_server.c "$DART_HOME/include/dart_api_dl.c"

# Link based on OS
OS=$(uname -s)
case "$OS" in
    Darwin)
        echo "Building for macOS..."
        gcc -dynamiclib -undefined dynamic_lookup -o libnameserver.dylib isolate_name_server.o dart_api_dl.o
        echo "Built: libnameserver.dylib"
        ;;
    Linux)
        echo "Building for Linux..."
        gcc -shared -o libnameserver.so isolate_name_server.o dart_api_dl.o
        echo "Built: libnameserver.so"
        ;;
    *)
        echo "Unsupported OS: $OS"
        exit 1
        ;;
esac