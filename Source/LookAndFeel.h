#pragma once

#include <JuceHeader.h>

namespace Colors
{
    const juce::Colour background     { 0xFF1A1A2E };
    const juce::Colour panelBg        { 0xFF16213E };
    const juce::Colour panelBorder    { 0xFF0F3460 };
    const juce::Colour knobFill       { 0xFF0F3460 };
    const juce::Colour knobOutline    { 0xFF533483 };
    const juce::Colour knobArc        { 0xFFE94560 };
    const juce::Colour knobIndicator  { 0xFFFFFFFF };
    const juce::Colour knobTrack      { 0xFF2A2A4A };
    const juce::Colour labelText      { 0xFFB8C0D4 };
    const juce::Colour valueText      { 0xFFE8ECF1 };
    const juce::Colour headerText     { 0xFFE94560 };
    const juce::Colour accentBlue     { 0xFF0F3460 };
    const juce::Colour accentPink     { 0xFFE94560 };
    const juce::Colour accentPurple   { 0xFF533483 };
    const juce::Colour comboBoxBg     { 0xFF0F3460 };
    const juce::Colour comboBoxText   { 0xFFE8ECF1 };
}

class JX67LookAndFeel : public juce::LookAndFeel_V4
{
public:
    JX67LookAndFeel()
    {
        setColour(juce::ResizableWindow::backgroundColourId, Colors::background);
        setColour(juce::Slider::textBoxOutlineColourId, juce::Colours::transparentBlack);
        setColour(juce::Slider::textBoxTextColourId, Colors::valueText);
        setColour(juce::ComboBox::backgroundColourId, Colors::comboBoxBg);
        setColour(juce::ComboBox::textColourId, Colors::comboBoxText);
        setColour(juce::ComboBox::outlineColourId, Colors::panelBorder);
        setColour(juce::PopupMenu::backgroundColourId, Colors::panelBg);
        setColour(juce::PopupMenu::textColourId, Colors::valueText);
        setColour(juce::PopupMenu::highlightedBackgroundColourId, Colors::accentPink);
        setColour(juce::PopupMenu::highlightedTextColourId, juce::Colours::white);
    }

    void drawRotarySlider(juce::Graphics& g, int x, int y, int width, int height,
                          float sliderPos, float rotaryStartAngle, float rotaryEndAngle,
                          juce::Slider& slider) override
    {
        auto bounds = juce::Rectangle<int>(x, y, width, height).toFloat().reduced(4.0f);
        auto radius = juce::jmin(bounds.getWidth(), bounds.getHeight()) / 2.0f;
        auto centreX = bounds.getCentreX();
        auto centreY = bounds.getCentreY();
        auto rx = centreX - radius;
        auto ry = centreY - radius;
        auto rw = radius * 2.0f;
        auto angle = rotaryStartAngle + sliderPos * (rotaryEndAngle - rotaryStartAngle);

        // Track (background arc)
        float trackThickness = 3.0f;
        juce::Path trackArc;
        trackArc.addCentredArc(centreX, centreY, radius - 2.0f, radius - 2.0f,
                               0.0f, rotaryStartAngle, rotaryEndAngle, true);
        g.setColour(Colors::knobTrack);
        g.strokePath(trackArc, juce::PathStrokeType(trackThickness, juce::PathStrokeType::curved,
                                                     juce::PathStrokeType::rounded));

        // Value arc
        if (sliderPos > 0.0f) {
            juce::Path valueArc;
            valueArc.addCentredArc(centreX, centreY, radius - 2.0f, radius - 2.0f,
                                   0.0f, rotaryStartAngle, angle, true);
            g.setColour(Colors::knobArc);
            g.strokePath(valueArc, juce::PathStrokeType(trackThickness, juce::PathStrokeType::curved,
                                                         juce::PathStrokeType::rounded));
        }

        // Knob body
        float knobRadius = radius * 0.65f;
        auto knobBounds = juce::Rectangle<float>(centreX - knobRadius, centreY - knobRadius,
                                                  knobRadius * 2.0f, knobRadius * 2.0f);

        // Gradient fill for 3D look
        juce::ColourGradient gradient(Colors::knobFill.brighter(0.2f), centreX, centreY - knobRadius,
                                       Colors::knobFill.darker(0.3f), centreX, centreY + knobRadius, false);
        g.setGradientFill(gradient);
        g.fillEllipse(knobBounds);

        // Knob outline
        g.setColour(Colors::knobOutline.withAlpha(0.6f));
        g.drawEllipse(knobBounds, 1.5f);

        // Pointer / indicator line
        juce::Path pointer;
        auto pointerLength = knobRadius * 0.6f;
        auto pointerThickness = 2.5f;
        pointer.addRoundedRectangle(-pointerThickness * 0.5f, -knobRadius + 4.0f,
                                     pointerThickness, pointerLength, 1.0f);
        pointer.applyTransform(juce::AffineTransform::rotation(angle).translated(centreX, centreY));
        g.setColour(Colors::knobIndicator);
        g.fillPath(pointer);
    }

    void drawLabel(juce::Graphics& g, juce::Label& label) override
    {
        g.fillAll(label.findColour(juce::Label::backgroundColourId));

        if (!label.isBeingEdited()) {
            auto alpha = label.isEnabled() ? 1.0f : 0.5f;
            auto font = getLabelFont(label);
            g.setColour(label.findColour(juce::Label::textColourId).withMultipliedAlpha(alpha));
            g.setFont(font);

            auto textArea = getLabelBorderSize(label).subtractedFrom(label.getLocalBounds());
            g.drawFittedText(label.getText(), textArea, label.getJustificationType(),
                             juce::jmax(1, (int)((float)textArea.getHeight() / font.getHeight())),
                             label.getMinimumHorizontalScale());
        }
    }

    juce::Font getLabelFont(juce::Label& label) override
    {
        return juce::Font(12.0f);
    }

    void drawComboBox(juce::Graphics& g, int width, int height, bool isButtonDown,
                      int buttonX, int buttonY, int buttonW, int buttonH,
                      juce::ComboBox& box) override
    {
        auto bounds = juce::Rectangle<int>(0, 0, width, height).toFloat().reduced(0.5f);
        g.setColour(box.findColour(juce::ComboBox::backgroundColourId));
        g.fillRoundedRectangle(bounds, 4.0f);
        g.setColour(box.findColour(juce::ComboBox::outlineColourId));
        g.drawRoundedRectangle(bounds, 4.0f, 1.0f);

        // Arrow
        juce::Path arrow;
        auto arrowX = (float)width - 15.0f;
        auto arrowY = (float)height * 0.5f;
        arrow.addTriangle(arrowX - 4.0f, arrowY - 2.0f,
                          arrowX + 4.0f, arrowY - 2.0f,
                          arrowX, arrowY + 3.0f);
        g.setColour(box.findColour(juce::ComboBox::textColourId).withAlpha(0.6f));
        g.fillPath(arrow);
    }
};
