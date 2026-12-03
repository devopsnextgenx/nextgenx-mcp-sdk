from conan import ConanFile
from conan.tools.cmake import CMake, CMakeToolchain, cmake_layout

class CppmcpConan(ConanFile):
    name = "cppmcp"
    version = "0.1.0"
    license = "MIT"
    settings = "os", "compiler", "build_type", "arch"
    exports_sources = "*"
    def layout(self):
        cmake_layout(self)
    def generate(self):
        tc = CMakeToolchain(self)
        tc.variables["CPPMCP_BUILD_TESTS"] = False
        tc.generate()
    def build(self):
        cmake = CMake(self)
        cmake.configure()
        cmake.build()
    def package(self):
        cmake = CMake(self)
        cmake.install()
