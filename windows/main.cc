#include <flutter/flutter_engine.h>
#include <flutter/dart_project.h>

#include "runner.h"

int main(int argc, char** argv) {
  // Start the Flutter engine
  flutter::DartProject project(L"data");
  flutter::FlutterEngine engine(project);

  // Run the engine
  if (!engine.Run()) {
    return EXIT_FAILURE;
  }

  return EXIT_SUCCESS;
}
