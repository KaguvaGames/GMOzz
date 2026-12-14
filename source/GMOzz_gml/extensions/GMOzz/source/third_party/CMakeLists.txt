cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party, vendored and unchanged:
#  - ozz/    ozz-animation 0.17.0 (MIT, Guillaume Blanc): include/ and the sources of base, animation/runtime,
#            animation/offline (without its file importers and command line tools) and geometry/runtime. See VERSION.txt.
#  - cgltf/  cgltf 1.15 (MIT, Johannes Kuhlmann), one header; compiled in src/native/gmoz_gltf.cpp.
#
#  - To update ozz: copy the same folders of a new release over it, update VERSION.txt and gmoz_core.cpp's version, and
#    check gmoz_files.cpp: it checks the headers of ozz files before ozz reads them (Animation 7, Skeleton 2).
#  - Built as an OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do
#    not absorb the static libraries they link.
# =============================================================================

add_library(ext_third_party INTERFACE)

set(OZZ_ROOT "${CMAKE_CURRENT_LIST_DIR}/ozz")
if(NOT EXISTS "${OZZ_ROOT}/include/ozz/animation/runtime/skeleton.h")
  message(FATAL_ERROR "[third_party] ozz-animation sources not found in ${OZZ_ROOT}")
endif()
file(GLOB_RECURSE OZZ_SOURCES CONFIGURE_DEPENDS "${OZZ_ROOT}/src/*.cc")

add_library(tp_ozz OBJECT ${OZZ_SOURCES})
set_target_properties(tp_ozz PROPERTIES POSITION_INDEPENDENT_CODE ON CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON)
target_include_directories(tp_ozz PRIVATE "${OZZ_ROOT}/include" "${OZZ_ROOT}/src")
if(MSVC)
  target_compile_definitions(tp_ozz PRIVATE _CRT_SECURE_NO_WARNINGS)
  target_compile_options(tp_ozz PRIVATE /W1 /wd4530)
else()
  target_compile_options(tp_ozz PRIVATE -w -ffp-contract=off)
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_ozz>)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${OZZ_ROOT}/include" "${OZZ_ROOT}/src" "${CMAKE_CURRENT_LIST_DIR}/cgltf")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread)
endif()
