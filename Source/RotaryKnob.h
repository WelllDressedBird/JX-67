#pragma once

#include <JuceHeader.h>
#include "LookAndFeel.h"

class RotaryKnob : public juce::Component
{
public:
    RotaryKnob(const juce::String& labelText)
    {
        slider.setSliderStyle(juce::Slider::RotaryHorizontalVerticalDrag);
        slider.setTextBoxStyle(juce::Slider::TextBoxBelow, false, 60, 16);
        slider.setRotaryParameters(juce::degreesToRadians(225.0f),
                                   juce::degreesToRadians(495.0f), true);
        addAndMakeVisible(slider);

        label.setText(labelText, juce::dontSendNotification);
        label.setJustificationType(juce::Justification::centred);
        label.setColour(juce::Label::textColourId, Colors::labelText);
        label.setFont(juce::Font(11.0f));
        addAndMakeVisible(label);
    }

    void resized() override
    {
        auto bounds = getLocalBounds();
        label.setBounds(bounds.removeFromBottom(16));
        slider.setBounds(bounds);
    }

    juce::Slider slider;
    juce::Label label;

    std::unique_ptr<juce::AudioProcessorValueTreeState::SliderAttachment> attachment;
};
