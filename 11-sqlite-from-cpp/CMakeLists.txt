cmake_minimum_required(VERSION 3.16)
project(ds_lite_sqlite_demo LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(inventory_demo main.cpp)

# System libsqlite3. On macOS this is the library from the Xcode command
# line tools. On Linux it is the library from libsqlite3-dev.
find_package(SQLite3 REQUIRED)
target_link_libraries(inventory_demo PRIVATE SQLite::SQLite3)

if(MSVC)
  target_compile_options(inventory_demo PRIVATE /W4)
else()
  target_compile_options(inventory_demo PRIVATE -Wall -Wextra -Wpedantic)
endif()
