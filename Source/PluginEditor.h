#pragma once

#include <JuceHeader.h>
#include "PluginProcessor.h"
#include "LookAndFeel.h"
#include "RotaryKnob.h"

class JX67AudioProcessorEditor : public juce::AudioProcessorEditor,
                                 private juce::Timer
{
public:
    JX67AudioProcessorEditor(JX67AudioProcessor&);
    ~JX67AudioProcessorEditor() override;

    void paint(juce::Graphics&) override;
    void resized() override;

private:
    void timerCallback() override;
    void updatePresetDisplay();
    void loadPreset(int index);
    void showPresetMenu();

    JX67AudioProcessor& audioProcessor;
    JX67LookAndFeel jx67LookAndFeel;

    // Preset browser
    juce::TextButton prevPresetButton { "<" };
    juce::TextButton nextPresetButton { ">" };
    juce::TextButton presetNameButton;
    int displayedProgram = -1;

    // Section panel drawing
    struct Section {
        juce::String name;
        juce::Rectangle<int> bounds;
    };
    std::vector<Section> sections;

    void drawSection(juce::Graphics& g, const juce::String& name, juce::Rectangle<int> bounds);

    // Oscillator
    RotaryKnob oscMixKnob   { "OSC MIX" };
    RotaryKnob oscTuneKnob  { "TUNE" };
    RotaryKnob oscFineKnob  { "FINE" };
    RotaryKnob noiseKnob    { "NOISE" };

    // Glide
    RotaryKnob glideRateKnob { "RATE" };
    RotaryKnob glideBendKnob { "BEND" };
    juce::ComboBox glideModeBox;
    juce::Label glideModeLabel;
    std::unique_ptr<juce::AudioProcessorValueTreeState::ComboBoxAttachment> glideModeAttachment;

    // Filter
    RotaryKnob filterFreqKnob     { "CUTOFF" };
    RotaryKnob filterResoKnob     { "RESO" };
    RotaryKnob filterEnvKnob      { "ENV AMT" };
    RotaryKnob filterLFOKnob      { "LFO" };
    RotaryKnob filterVelocityKnob { "VELOCITY" };

    // Filter Envelope
    RotaryKnob filterAttackKnob   { "ATTACK" };
    RotaryKnob filterDecayKnob    { "DECAY" };
    RotaryKnob filterSustainKnob  { "SUSTAIN" };
    RotaryKnob filterReleaseKnob  { "RELEASE" };

    // Amp Envelope
    RotaryKnob envAttackKnob   { "ATTACK" };
    RotaryKnob envDecayKnob    { "DECAY" };
    RotaryKnob envSustainKnob  { "SUSTAIN" };
    RotaryKnob envReleaseKnob  { "RELEASE" };

    // LFO / Modulation
    RotaryKnob lfoRateKnob  { "RATE" };
    RotaryKnob vibratoKnob  { "VIBRATO" };

    // Master
    RotaryKnob outputLevelKnob { "LEVEL" };
    RotaryKnob octaveKnob      { "OCTAVE" };
    RotaryKnob tuningKnob      { "TUNING" };
    juce::ComboBox polyModeBox;
    juce::Label polyModeLabel;
    std::unique_ptr<juce::AudioProcessorValueTreeState::ComboBoxAttachment> polyModeAttachment;

    JUCE_DECLARE_NON_COPYABLE_WITH_LEAK_DETECTOR(JX67AudioProcessorEditor)
};
