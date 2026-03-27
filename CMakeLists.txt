cmake_minimum_required(VERSION 3.21)
project(JX11 VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Find JUCE
find_package(JUCE CONFIG REQUIRED)

# Create plugin targets
juce_add_plugin(JX11
    COMPANY_NAME "The Audio Programmer"
    PLUGIN_MANUFACTURER_CODE TAPr
    PLUGIN_CODE JX11
    FORMATS VST3 Standalone
    IS_SYNTH TRUE
    NEEDS_MIDI_INPUT TRUE
    NEEDS_MIDI_OUTPUT FALSE
    IS_MIDI_EFFECT FALSE
    EDITOR_WANTS_KEYBOARD_FOCUS FALSE
)

# Add source files
target_sources(JX11 PRIVATE
    Source/PluginProcessor.cpp
    Source/PluginEditor.cpp
    Source/Synth.cpp
)

# Link JUCE modules
target_link_libraries(JX11 PRIVATE
    juce::juce_audio_basics
    juce::juce_audio_devices
    juce::juce_audio_formats
    juce::juce_audio_plugin_client
    juce::juce_audio_processors
    juce::juce_audio_utils
    juce::juce_core
    juce::juce_data_structures
    juce::juce_events
    juce::juce_graphics
    juce::juce_gui_basics
    juce::juce_gui_extra
    juce::juce_dsp
)

# Compiler-specific settings for Windows
if(MSVC)
    target_compile_options(JX11 PRIVATE /W4)
else()
    target_compile_options(JX11 PRIVATE -Wall -Wextra)
endif()
