# Replace a module's source list with documented build-tree copies. The caller
# passes the name of its source-list variable; headers stay in the source tree.
function(materialx_prepare_python_sources module source_variable)
    # Without documentation, leave the caller's original source list intact.
    if(NOT MATERIALX_BUILD_DOCS)
        return()
    endif()

    # Use exactly the caller's selected files for generation and compilation. The caller handles
    # source discovery and optional-library exclusions.
    set(output_dir "${CMAKE_CURRENT_BINARY_DIR}/generated")
    set(stamp "${CMAKE_CURRENT_BINARY_DIR}/pybind_docs.stamp")
    set(options "${CMAKE_CURRENT_BINARY_DIR}/pybind_docs.options")
    set(file_list "${CMAKE_CURRENT_BINARY_DIR}/pybind_docs.inputs")
    set(inputs "${${source_variable}}")
    set(outputs)
    foreach(input IN LISTS inputs)
        file(RELATIVE_PATH relative "${CMAKE_CURRENT_SOURCE_DIR}" "${input}")
        list(APPEND outputs "${output_dir}/${relative}")
    endforeach()

    # Pass paths through a manifest to avoid command-line length limits.
    string(JOIN "\n" input_paths ${inputs})
    file(CONFIGURE OUTPUT "${file_list}" CONTENT "${input_paths}\n" @ONLY)

    # Record settings as a file dependency so option changes trigger generation. file(CONFIGURE)
    # preserves its timestamp when the content is unchanged.
    file(CONFIGURE OUTPUT "${options}"
         CONTENT "force=${MATERIALX_PYTHON_FORCE_REPLACE_DOCS}\ninputs=${inputs}\n")

    # Read checked-in files and Doxygen XML, writing only to the build tree.
    set(args -d "${CMAKE_BINARY_DIR}/documents/doxygen_xml"
             -p "${CMAKE_CURRENT_SOURCE_DIR}"
             --output_dir "${output_dir}"
             --file_list "${file_list}")
    if(MATERIALX_PYTHON_FORCE_REPLACE_DOCS)
        list(APPEND args --force)
    endif()

    # Makefiles do not recover missing BYPRODUCTS automatically. Check only existence here; parsing
    # and generation remain timestamp-driven.
    set(check "${CMAKE_CURRENT_BINARY_DIR}/check_pybind_outputs.cmake")
    set(check_content "")
    foreach(output IN LISTS outputs)
        string(APPEND check_content "if(NOT EXISTS [==[${output}]==])\n  file(REMOVE [==[${stamp}]==])\nendif()\n")
    endforeach()
    file(CONFIGURE OUTPUT "${check}" CONTENT "${check_content}" @ONLY)
    add_custom_target(${module}DocsCheck COMMAND "${CMAKE_COMMAND}" -P "${check}" VERBATIM)

    # The stamp records successful processing even if no generated content changed. Source copies
    # are BYPRODUCTS so their timestamps can stay intact, avoiding recompilation when a
    # documentation update has no effect on them.
    add_custom_command(
        OUTPUT "${stamp}"
        BYPRODUCTS ${outputs}
        COMMAND "${PYTHON_EXECUTABLE}" "${CMAKE_SOURCE_DIR}/python/Scripts/pybind_docs.py" ${args}
        COMMAND "${CMAKE_COMMAND}" -E touch "${stamp}"
        DEPENDS ${inputs}
                "${file_list}"
                "${options}"
                "${CMAKE_SOURCE_DIR}/python/Scripts/pybind_docs.py"
                "${CMAKE_BINARY_DIR}/documents/html/index.html"
                "${CMAKE_BINARY_DIR}/documents/doxygen_xml/index.xml"
        COMMENT "Generating ${module} binding documentation"
        VERBATIM)

    # Finish Doxygen and the missing-output check before evaluating generation. Expose this
    # module's generation through the aggregate PyBindDocs target.
    add_custom_target(${module}Docs DEPENDS "${stamp}")
    add_dependencies(${module}Docs MaterialXDocs ${module}DocsCheck)
    add_dependencies(PyBindDocs ${module}Docs)

    # Retain lookup of headers adjacent to the original binding sources.
    include_directories("${CMAKE_CURRENT_SOURCE_DIR}")

    # Replace the caller's source list with the generated copies to compile.
    set(${source_variable} "${outputs}" PARENT_SCOPE)
endfunction()
