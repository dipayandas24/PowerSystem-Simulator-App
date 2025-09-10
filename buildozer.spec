[app]

# (str) Title of your application
title = Final Year Project

# (str) Package name
package.name = finalyrproject

# (str) Package domain (must be unique for Play Store)
package.domain = org.example

# (str) Source code where main.py is located
source.dir = .

# (str) Main entry point of the app
source.main = main.py

# (list) Files to include
source.include_exts = py,png,jpg,kv,atlas,txt

# (str) Application versioning (method 1)
version = 0.1

# (list) Application requirements
# Add any extra libraries you use in requirements.txt here too
requirements = python3,kivy==2.3.1,numpy

# (str) Icon of the application
icon.filename = assets/generator.png

# (str) Supported orientation (landscape, sensorLandscape, portrait or all)
orientation = portrait

# (bool) Indicate if the application should be fullscreen
fullscreen = 0


[buildozer]

# (str) Application platform
log_level = 2

# (bool) Copy library instead of making a libpymodules.so
# useful for debugging
copy_libs = 1


[app:android]

# (str) Android entry point, default is ok
android.entrypoint = org.kivy.android.PythonActivity

# (str) Android application theme, default is ok
android.theme = @android:style/Theme.NoTitleBar

# (int) Minimum API (8 = Android 2.2)
android.minapi = 21

# (int) Target API, should be as high as possible
android.target = 33

# (int) Android SDK version to use
android.sdk = 33

# (int) Android NDK version to use
android.ndk = 25b

# (str) Android NDK directory (if empty, it will be automatically downloaded)
# android.ndk_path =

# (str) Android SDK directory (if empty, it will be automatically downloaded)
# android.sdk_path =

# (list) Permissions your app requires (add as needed)
android.permissions = INTERNET,WRITE_EXTERNAL_STORAGE,READ_EXTERNAL_STORAGE
