find_package(Qt6 COMPONENTS QuickTest REQUIRED)

# Runs the tst_*.qml files of this directory with the stand-in of Nemo.Alarms in imports
add_executable(tst_qml tst_qml.cpp)
target_compile_definitions(tst_qml PRIVATE QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(tst_qml Qt6::QuickTest)
add_test(NAME tst_qml COMMAND tst_qml)
set_tests_properties(tst_qml PROPERTIES
	ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QML_IMPORT_PATH=${CMAKE_CURRENT_SOURCE_DIR}/imports")

# Runs the application with the steps of steps/glacier-alarmclock.steps and the stand-in of Nemo.Alarms, and saves
# the pictures in build/screenshots
set(UI_STEPS_ENVIRONMENT
	QT_QPA_PLATFORM=offscreen
	QML_IMPORT_PATH=${CMAKE_CURRENT_SOURCE_DIR}/imports
	GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/steps/glacier-alarmclock.steps
	GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots)
add_test(NAME ui_steps COMMAND glacier-alarmclock)
set_tests_properties(ui_steps PROPERTIES
	TIMEOUT 120
	ENVIRONMENT "${UI_STEPS_ENVIRONMENT}")
