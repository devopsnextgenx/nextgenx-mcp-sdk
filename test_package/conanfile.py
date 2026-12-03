from conan import ConanFile
from conan.tools.cmake import CMake, cmake_layout
import os
class TestPackage(ConanFile):
    settings = "os", "compiler", "build_type", "arch"
    def layout(self): cmake_layout(self)
    def build(self):
        cmake = CMake(self); cmake.configure(); cmake.build()
    def test(self):
        self.run(os.path.join(self.cpp.build.bindir, "example"), run_environment=True)
