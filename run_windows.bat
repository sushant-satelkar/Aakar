@echo off
set JAVA_HOME=C:\Program Files\Android\Android Studio\jbr
set PATH=C:\Users\Admin\flutter\bin;C:\Users\Admin\tools;%JAVA_HOME%\bin;%LOCALAPPDATA%\Android\Sdk\platform-tools;%PATH%
echo Running AAKAR on Windows...
flutter run -d windows
