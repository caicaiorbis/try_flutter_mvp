#include "runner.h"

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include <windows.h>

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., debugging)
  AttachConsole(ATTACH_PARENT_PROCESS);

  // Initialize COM
  CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  // Create Flutter project
  flutter::DartProject project(L"data");

  // Create Flutter view controller
  std::vector<std::string> arguments;
  for (int i = 0; i < __argc; i++) {
    arguments.push_back(utf8_from_wstring(__wargv[i]));
  }

  project.set_dart_entrypoint_arguments(std::move(arguments));

  FlutterViewController controller{instance, show_command, project};
  RegisterPlugins(&controller);

  // Set window title
  HWND hwnd = controller.GetNativeWindow();
  SetWindowTitle(hwnd, L"Project Assistant - 项目助手");

  // Set minimum window size
  SetWindowPos(hwnd, nullptr, 0, 0, 1280, 800, SWP_NOMOVE | SWP_NOZORDER);

  // Run the Flutter message loop
  return controller.Run();
}
