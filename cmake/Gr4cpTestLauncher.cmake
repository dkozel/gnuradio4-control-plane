# Runs the command after "--" with the directories DIRS_FILE lists, one per line, in front of PATH, and exits with
# the command's status. gr4cp_discover_tests() makes it the TEST_LAUNCHER of the tests on Windows, which has no RPATH.
#
#   cmake -DDIRS_FILE=<file> -P Gr4cpTestLauncher.cmake -- <command> [<argument>...]

cmake_minimum_required(VERSION 3.29) # cmake_language(EXIT)

set(command)
set(after_separator FALSE)
math(EXPR last "${CMAKE_ARGC} - 1")
foreach(i RANGE 1 ${last})
  if(after_separator)
    # escaped, so that an argument holding a ';' stays one argument
    string(REPLACE ";" "\\;" argument "${CMAKE_ARGV${i}}")
    list(APPEND command "${argument}")
  elseif(CMAKE_ARGV${i} STREQUAL "--")
    set(after_separator TRUE)
  endif()
endforeach()
if(NOT command)
  message(FATAL_ERROR "usage: cmake -DDIRS_FILE=<file> -P Gr4cpTestLauncher.cmake -- <command> [<argument>...]")
endif()

file(STRINGS "${DIRS_FILE}" directories)
cmake_path(CONVERT "${directories}" TO_NATIVE_PATH_LIST directories)
if(CMAKE_HOST_WIN32)
  set(separator ";")
else()
  set(separator ":")
endif()
if("$ENV{PATH}" STREQUAL "")
  set(ENV{PATH} "${directories}")
else()
  set(ENV{PATH} "${directories}${separator}$ENV{PATH}")
endif()

execute_process(COMMAND ${command} RESULT_VARIABLE status)
if(NOT status MATCHES "^[0-9]+$")
  # a process that did not exit normally is reported as text, such as "Exit code 0xc0000135" for a missing DLL
  message(NOTICE "${status}")
  set(status 1)
endif()
cmake_language(EXIT ${status})
