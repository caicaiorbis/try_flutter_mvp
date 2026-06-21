#ifndef RUNNER_RUNNER_H_
#define RUNNER_RUNNER_H_

#include <windows.h>

#include <flutter/flutter_view_controller.h>
#include <flutter/plugin_registrar.h>
#include <flutter/plugins.h>

#include <memory>
#include <string>
#include <vector>

void RegisterPlugins(flutter::FlutterViewController* controller);

std::string utf8_from_wstring(const wchar_t* wstr);

#endif  // RUNNER_RUNNER_H_
