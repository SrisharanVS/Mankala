# Android Setup Guide for MankalaNextGen

Follow these steps to set up and build MankalaNextGen for Android using QtCreator.

## 1. Fork and Clone the Repository

Fork this repository on GitHub, then clone it to your local machine:

```sh
git clone https://invent.kde.org/srisharanvs/mankalanextgen
cd MankalaNextGen
```

## 2. Build MankalaEngine for Android

Clone or update the MankalaEngine repository, then build it for Android using the following commands (adjust paths as needed):

```sh
cmake ~/dev/mankalaengine \
  -DCMAKE_TOOLCHAIN_FILE=$HOME/Android/Sdk/ndk/26.1.10909125/build/cmake/android.toolchain.cmake \
  -DANDROID_ABI=x86_64 \
  -DANDROID_PLATFORM=android-21 \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_RUNTIME_OUTPUT_DIRECTORY=bin \
  -DCMAKE_LIBRARY_OUTPUT_DIRECTORY=lib \
  -DCMAKE_ARCHIVE_OUTPUT_DIRECTORY=lib \
  -DCMAKE_INSTALL_INCLUDEDIR=include \
  -DCMAKE_INSTALL_PREFIX=$PWD
cmake --build .
cmake --install .
```

## 3. Set the MankalaEngine Directory

Edit the top-level `CMakeLists.txt` in your MankalaNextGen project to point to your Android build of MankalaEngine:

```cmake
set(MankalaEngine_DIR "/absolute/path/to/your/mankalaengine-android/lib/cmake/mankalaengine")
```

Adjust the `target_include_directories` path if needed.

## 4. Open the Project in QtCreator

- Open the root `CMakeLists.txt` in QtCreator.
- Choose the Android kit and select the appropriate architecture (e.g., `x86_64`).
- Start an Android Virtual Device (AVD) using the Android Studio AVD Manager or `avdmanager`.
- Build and deploy the project to your AVD from within QtCreator.

## Notes
- Ensure your Qt installation includes Android support and the correct NDK version.
- All dependencies are managed via CMake and QtCreator.
- For troubleshooting, refer to the README or INSTALL.md. 