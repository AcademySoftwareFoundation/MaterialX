# MaterialX Overview

MaterialX is an open standard for representing rich material and look-development content in computer graphics, enabling its platform-independent description and exchange across applications and renderers.  Launched at [Industrial Light & Magic](https://www.ilm.com/) in 2012, MaterialX has been a key technology in their feature films and real-time experiences since _Star Wars: The Force Awakens_ and _Millennium Falcon: Smugglers Run_.  The project was released as open source in 2017, with companies including Sony Pictures Imageworks, Pixar, Autodesk, Adobe, and SideFX contributing to its ongoing development.  In 2021, MaterialX became the seventh hosted project of the [Academy Software Foundation](https://www.aswf.io/).

## Quick Start for Developers

- Download the latest version of the [CMake](https://cmake.org/) build system.
- Point CMake to the root of the MaterialX library and generate C++ projects for your platform and compiler.
- Select the `MATERIALX_BUILD_PYTHON` option to build Python bindings.
- Select the `MATERIALX_BUILD_VIEWER` option to build the [MaterialX Viewer](https://github.com/AcademySoftwareFoundation/MaterialX/blob/main/documents/DeveloperGuide/Viewer.md).
- Select the `MATERIALX_BUILD_GRAPH_EDITOR` option to build the [MaterialX Graph Editor](https://github.com/AcademySoftwareFoundation/MaterialX/blob/main/documents/DeveloperGuide/GraphEditor.md). 

## Supported Platforms

The MaterialX codebase requires a compiler with support for C++17, and can be built with any of the following:

- Microsoft Visual Studio 2017 or newer
- GCC 8 or newer
- Clang 5 or newer

The Python bindings for MaterialX are based on [PyBind11](https://github.com/pybind/pybind11), and support Python versions 3.9 and greater.

On macOS, you'll need to [install Xcode](https://developer.apple.com/xcode/resources/), in order to get access to the Metal Tools as well as compiler toolchains.

## Building MaterialX

### Building MaterialX C++

The MaterialX C++ libraries are automatically included when building MaterialX through CMake.

To enable OpenImageIO and OpenColorIO support in MaterialX builds, the following additional options may be used:

- `MATERIALX_BUILD_OIIO`: Requests that MaterialXRender be built with OpenImageIO in addition to stb_image, extending the set of supported image formats.  The minimum supported version of OpenImageIO is 2.2.
- `MATERIALX_BUILD_OCIO`: Requests that MaterialXGenShader be built with support for custom OpenColorIO color spaces and transforms.  The minimum supported version of OpenColorIO is 2.4.
- `MATERIALX_BUILD_GEN_WGSL`: Builds the native WGSL (`genwgsl`) shader generator and transpiles the WGSL node library from `genglsl` (requires Python and [naga](https://github.com/gfx-rs/wgpu/tree/trunk/naga) when generating). See [WGSL Shader Generation](WGSLShaderGeneration.md).

See the [MaterialX Unit Tests](https://github.com/AcademySoftwareFoundation/MaterialX/tree/main/source/MaterialXTest) page for documentation on shader generation and render testing in GLSL, OSL, MDL, and WGSL.

### Building MaterialX Python

By default, the `MATERIALX_BUILD_PYTHON` option will use the active version of Python in the developer's path.  To select a specific version of Python, use one or more of the following advanced options:

- `MATERIALX_PYTHON_VERSION`: Python version to be used in building the MaterialX Python package (e.g. `3.9`)
- `MATERIALX_PYTHON_EXECUTABLE`: Python executable to be used in building the MaterialX Python package (e.g. `C:/Python39/python.exe`)

Additional options for the generation of MaterialX Python include the following:

- `MATERIALX_PYTHON_PYBIND11_DIR`: Path to a folder containing the PyBind11 source to be used in building MaterialX Python. Defaults to the included PyBind11 source.

### Building The MaterialX Viewer

Select the `MATERIALX_BUILD_VIEWER` option to build the MaterialX Viewer.  Installation will copy the `MaterialXView` executable to a `bin/` directory within the selected install folder.

### Building API Documentation

To generate HTML documentation for the MaterialX C++ API, make sure a version of [Doxygen](https://www.doxygen.org/) is on your path, and select the advanced option `MATERIALX_BUILD_DOCS` in CMake.  This option will add a target named `MaterialXDocs` to your project, which can be built as an independent step from your development environment.

## Build Methods

MaterialX can be built through the CMake GUI, the CMake command line, or any IDE that supports CMake.  The following sections describe each of these workflows.  The MaterialX Viewer and Graph Editor depend on Git submodules, so the repository should be cloned recursively before building these components.

### CMake GUI

The CMake GUI can be used to configure MaterialX and generate project files for your platform and compiler:

1. Set **Where is the source code** to the root of the MaterialX repository.
2. Set **Where to build the binaries** to a new build folder (e.g. `MaterialX/build`).
3. Click **Configure**, and select a generator for your platform and compiler when prompted.
4. Enable any desired build options, such as `MATERIALX_BUILD_VIEWER`, and click **Configure** again to apply them.
5. Click **Generate** to create the project files.
6. Click **Open Project** to build MaterialX in your development environment, or build from the command line as described below.

### CMake Command Line

The following commands configure and build MaterialX with the default generator and compiler for your system, enabling the MaterialX Viewer and Graph Editor:

```
cd MaterialX
cmake -S . -B build -DMATERIALX_BUILD_VIEWER=ON -DMATERIALX_BUILD_GRAPH_EDITOR=ON
cmake --build build --config Release
```

The `--config` option selects the build configuration when using a multi-configuration generator such as Visual Studio or Xcode, and is ignored by single-configuration generators such as Makefiles and Ninja.

To select a specific generator and compiler, use the `-G` option and the `CMAKE_C_COMPILER` and `CMAKE_CXX_COMPILER` variables.  For example, the following commands configure MaterialX with the Ninja generator and the Clang compiler:

```
cmake -G Ninja -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -S . -B build
cmake --build build
```

Additional examples of command-line builds on each supported platform may be found in the [MaterialX CI workflow](https://github.com/AcademySoftwareFoundation/MaterialX/blob/main/.github/workflows/main.yml).

### IDEs

MaterialX should work in any IDE that supports CMake, or that CMake can generate a project for.  Some common IDEs are listed here to help developers get started.

#### CLion

[CLion](https://www.jetbrains.com/clion/) is a cross-platform IDE that can be used to develop MaterialX.  Additionally, it includes CMake and is free for non-commercial use.

To get started with CLion, open the MaterialX repository directly, and it will load the CMake project for you.  If you want to enable features like Python, go to `Settings -> Build, Execution and Deployment -> CMake` and configure the CMake Options, for example:

```
-DMATERIALX_BUILD_PYTHON=ON
-DMATERIALX_BUILD_VIEWER=ON
-DMATERIALX_BUILD_GRAPH_EDITOR=ON
```

To build, either select `Build -> Build Project` or select a specific configuration to build.  To install, select `Build -> Install`.

## Installing MaterialX

Building the `install` target of your project will install the MaterialX C++ and Python libraries to the folder specified by the `CMAKE_INSTALL_PREFIX` setting, and will install MaterialX Python as a third-party library in your Python environment.  Installation of MaterialX Python as a third-party library can be disabled by setting `MATERIALX_INSTALL_PYTHON` to `OFF`.

## MaterialX Versioning

In versions 1.x, the MaterialX codebase used a modified semantic versioning system, where the *major* and *minor* versions matched those of the corresponding [MaterialX Specification](https://materialx.org/Specification.html), and the *build* version represented engineering advances within that specification version.

Beginning with version 2.0.0, the MaterialX project follows [Semantic Versioning](https://semver.org/), where each release is identified by a *major*, *minor*, and *patch* version:

- A *patch* release contains only bug fixes and optimizations, and its libraries are binary compatible with earlier patch releases of the same minor version.
- A *minor* release allows additions to the syntax of MaterialX documents and to the API for reading, writing, and editing them, along with changes to the nodes of the data libraries and breaking changes to the API for shader generation and rendering.
- A *major* release also allows breaking changes to the syntax of MaterialX documents and to the API for reading, writing, and editing them.

Documents from earlier versions remain valid in each new release, and are upgraded at import time by the `Document::upgradeVersion()` method.  See the [MaterialX Versioning](https://github.com/AcademySoftwareFoundation/MaterialX/blob/main/documents/DeveloperGuide/Versioning.md) page for the complete versioning policy.

## Additional Links

- The main [MaterialX website](http://www.materialx.org) provides background on the project's history, industry collaborations, and recent presentations.
- The [Python Scripts](https://github.com/materialx/MaterialX/tree/main/python/Scripts) folder contains standalone examples of MaterialX Python code.
- The [MaterialX Unit Tests](https://github.com/materialx/MaterialX/tree/main/source/MaterialXTest) folder contains examples of useful patterns for MaterialX C++.
- The [MaterialX Viewer](https://github.com/materialx/MaterialX/blob/main/documents/DeveloperGuide/Viewer.md) is a complete, cross-platform C++ application based upon [MaterialX Shader Generation](https://github.com/materialx/MaterialX/blob/main/documents/DeveloperGuide/ShaderGeneration.md)
