# cmake_minimum_required(VERSION 3.16)

# project(DataModelTest LANGUAGES CXX)

# enable_testing()

# find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS Test)
# find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS Test)

# set(CMAKE_AUTOUIC ON)
# set(CMAKE_AUTOMOC ON)
# set(CMAKE_AUTORCC ON)

# set(CMAKE_CXX_STANDARD 11)
# set(CMAKE_CXX_STANDARD_REQUIRED ON)

# add_executable(DataModelTest tst_datamodeltest.cpp)
# add_test(NAME DataModelTest COMMAND DataModelTest)

# target_link_libraries(DataModelTest PRIVATE Qt${QT_VERSION_MAJOR}::Test)

cmake_minimum_required(VERSION 3.14)

project(DataModelTest LANGUAGES CXX)

find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS Test)
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS Test Core)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_AUTOMOC ON)

# add the main application source files which contain DataModel implementation
set(SOURCES
    ../datamodel.cpp    # include the implementation file from the main project
    tst_datamodeltest.cpp
)

# make sure the test can find the header files from the main project
include_directories(..)  # Include the parent directory for header access

add_executable(DataModelTest ${SOURCES})
target_link_libraries(DataModelTest PRIVATE Qt${QT_VERSION_MAJOR}::Test Qt${QT_VERSION_MAJOR}::Core)

add_test(NAME DataModelTest COMMAND DataModelTest)
