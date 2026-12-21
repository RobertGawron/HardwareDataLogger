# ---- Static analysis with CodeChecker (log -> analyze -> parse html) ----

find_program(CODECHECKER_EXECUTABLE CodeChecker)
if(NOT CODECHECKER_EXECUTABLE)
  message(WARNING "CodeChecker not found. Skipping static analysis target.")
  return()
endif()


set(CODECHECKER_SKIP_FILE "${CMAKE_SOURCE_DIR}/DevOps/tmp/CodeCheckerSkipList")
set(CODECHECKER_SKIP_ARGS "")
if(EXISTS "${CODECHECKER_SKIP_FILE}")
  set(CODECHECKER_SKIP_ARGS --skip "${CODECHECKER_SKIP_FILE}")
endif()

# Output dirs
set(CODECHECKER_ANALYZE_DIR "${CMAKE_BINARY_DIR}/BuildArtifacts/StaticAnalysisIntermediary")
set(CODECHECKER_REPORT_DIR  "${CMAKE_BINARY_DIR}/BuildArtifacts/StaticAnalysis")
file(MAKE_DIRECTORY "${CODECHECKER_ANALYZE_DIR}" "${CODECHECKER_REPORT_DIR}")

set(CODECHECKER_HTML_INDEX "${CODECHECKER_REPORT_DIR}/index.html")
set(CODECHECKER_LOG_FILE   "${CODECHECKER_ANALYZE_DIR}/compile.json")


# What should CodeChecker log build?
# IMPORTANT: must NOT be "cstatic" to avoid recursion.
# If you have a main target, set it here; otherwise "all" is fine.
set(CODECHECKER_BUILD_TARGET "all")
# e.g.:
# set(CODECHECKER_BUILD_TARGET "FirmwarePCSimulator")

# Build command used by CodeChecker log (Ninja generator-agnostic via cmake --build)
set(CODECHECKER_BUILD_CMD
  "${CMAKE_COMMAND} --build \"${CMAKE_BINARY_DIR}\" --target ${CODECHECKER_BUILD_TARGET}"
)

add_custom_command(
  OUTPUT "${CODECHECKER_HTML_INDEX}"

  # 1) Capture compilation database by actually building (ensures module side files exist)
  COMMAND "${CODECHECKER_EXECUTABLE}" log
          -o "${CODECHECKER_LOG_FILE}"
          -b "${CODECHECKER_BUILD_CMD}"

  # 2) Run analysis based on captured build log
  COMMAND "${CODECHECKER_EXECUTABLE}" analyze
         # "${CODECHECKER_LOG_FILE}"
               "${CMAKE_BINARY_DIR}/compile_commands.json"
 
         --output "${CODECHECKER_ANALYZE_DIR}"
          --jobs 1
          --enable-all
          --disable clang-diagnostic-pre-c++20-compat-pedantic
          --disable checker:clang-diagnostic-c++98-compat
          --disable modernize-use-auto
          --disable altera-unroll-loops
          --disable cppcheck-missingIncludeSystem
          --disable cppcheck-toomanyconfigs
          --disable checker:clang-diagnostic-padded
          --disable altera-struct-pack-align
          --disable clang-diagnostic-weak-vtables
          --disable altera-id-dependent-backward-branch
          --disable bugprone-easily-swappable-parameters
          --disable clang-diagnostic-covered-switch-default

  # 3) Generate HTML report
  COMMAND "${CODECHECKER_EXECUTABLE}" parse
          "${CODECHECKER_ANALYZE_DIR}"
          --export html
          --output "${CODECHECKER_REPORT_DIR}"

  WORKING_DIRECTORY "${CMAKE_BINARY_DIR}"
  COMMENT "Running CodeChecker: log -> analyze -> parse(html)"
  VERBATIM
)

add_custom_target(cstatic DEPENDS "${CODECHECKER_HTML_INDEX}")