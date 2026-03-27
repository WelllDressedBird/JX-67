#include "PluginProcessor.h"
#include "PluginEditor.h"

static constexpr int knobSize = 80;
static constexpr int knobSpacing = 4;
static constexpr int sectionPadX = 10;
static constexpr int sectionPadTop = 28;
static constexpr int sectionPadBot = 8;
static constexpr int sectionSpacing = 6;

static void attachKnob(RotaryKnob& knob, juce::AudioProcessorValueTreeState& apvts,
                        const juce::ParameterID& paramID)
{
    knob.attachment = std::make_unique<juce::AudioProcessorValueTreeState::SliderAttachment>(
        apvts, paramID.getParamID(), knob.slider);
}

JX67AudioProcessorEditor::JX67AudioProcessorEditor(JX67AudioProcessor& p)
    : AudioProcessorEditor(&p), audioProcessor(p)
{
    setLookAndFeel(&jx67LookAndFeel);

    // Preset browser
    prevPresetButton.setColour(juce::TextButton::buttonColourId, Colors::panelBg);
    prevPresetButton.setColour(juce::TextButton::textColourOffId, Colors::accentPink);
    prevPresetButton.onClick = [this] { loadPreset(audioProcessor.getCurrentProgram() - 1); };
    addAndMakeVisible(prevPresetButton);

    nextPresetButton.setColour(juce::TextButton::buttonColourId, Colors::panelBg);
    nextPresetButton.setColour(juce::TextButton::textColourOffId, Colors::accentPink);
    nextPresetButton.onClick = [this] { loadPreset(audioProcessor.getCurrentProgram() + 1); };
    addAndMakeVisible(nextPresetButton);

    presetNameButton.setColour(juce::TextButton::buttonColourId, Colors::panelBg);
    presetNameButton.setColour(juce::TextButton::textColourOffId, Colors::valueText);
    presetNameButton.onClick = [this] { showPresetMenu(); };
    addAndMakeVisible(presetNameButton);

    updatePresetDisplay();
    startTimerHz(10);

    // Oscillator knobs
    addAndMakeVisible(oscMixKnob);
    addAndMakeVisible(oscTuneKnob);
    addAndMakeVisible(oscFineKnob);
    addAndMakeVisible(noiseKnob);

    attachKnob(oscMixKnob,  p.apvts, ParameterID::oscMix);
    attachKnob(oscTuneKnob, p.apvts, ParameterID::oscTune);
    attachKnob(oscFineKnob, p.apvts, ParameterID::oscFine);
    attachKnob(noiseKnob,   p.apvts, ParameterID::noise);

    // Glide
    addAndMakeVisible(glideRateKnob);
    addAndMakeVisible(glideBendKnob);

    attachKnob(glideRateKnob, p.apvts, ParameterID::glideRate);
    attachKnob(glideBendKnob, p.apvts, ParameterID::glideBend);

    glideModeBox.addItemList({ "Off", "Legato", "Always" }, 1);
    addAndMakeVisible(glideModeBox);
    glideModeAttachment = std::make_unique<juce::AudioProcessorValueTreeState::ComboBoxAttachment>(
        p.apvts, ParameterID::glideMode.getParamID(), glideModeBox);

    glideModeLabel.setText("MODE", juce::dontSendNotification);
    glideModeLabel.setJustificationType(juce::Justification::centred);
    glideModeLabel.setColour(juce::Label::textColourId, Colors::labelText);
    glideModeLabel.setFont(juce::Font(11.0f));
    addAndMakeVisible(glideModeLabel);

    // Filter knobs
    addAndMakeVisible(filterFreqKnob);
    addAndMakeVisible(filterResoKnob);
    addAndMakeVisible(filterEnvKnob);
    addAndMakeVisible(filterLFOKnob);
    addAndMakeVisible(filterVelocityKnob);

    attachKnob(filterFreqKnob,     p.apvts, ParameterID::filterFreq);
    attachKnob(filterResoKnob,     p.apvts, ParameterID::filterReso);
    attachKnob(filterEnvKnob,      p.apvts, ParameterID::filterEnv);
    attachKnob(filterLFOKnob,      p.apvts, ParameterID::filterLFO);
    attachKnob(filterVelocityKnob, p.apvts, ParameterID::filterVelocity);

    // Filter Envelope
    addAndMakeVisible(filterAttackKnob);
    addAndMakeVisible(filterDecayKnob);
    addAndMakeVisible(filterSustainKnob);
    addAndMakeVisible(filterReleaseKnob);

    attachKnob(filterAttackKnob,  p.apvts, ParameterID::filterAttack);
    attachKnob(filterDecayKnob,   p.apvts, ParameterID::filterDecay);
    attachKnob(filterSustainKnob, p.apvts, ParameterID::filterSustain);
    attachKnob(filterReleaseKnob, p.apvts, ParameterID::filterRelease);

    // Amp Envelope
    addAndMakeVisible(envAttackKnob);
    addAndMakeVisible(envDecayKnob);
    addAndMakeVisible(envSustainKnob);
    addAndMakeVisible(envReleaseKnob);

    attachKnob(envAttackKnob,  p.apvts, ParameterID::envAttack);
    attachKnob(envDecayKnob,   p.apvts, ParameterID::envDecay);
    attachKnob(envSustainKnob, p.apvts, ParameterID::envSustain);
    attachKnob(envReleaseKnob, p.apvts, ParameterID::envRelease);

    // LFO / Modulation
    addAndMakeVisible(lfoRateKnob);
    addAndMakeVisible(vibratoKnob);

    attachKnob(lfoRateKnob, p.apvts, ParameterID::lfoRate);
    attachKnob(vibratoKnob, p.apvts, ParameterID::vibrato);

    // Master
    addAndMakeVisible(outputLevelKnob);
    addAndMakeVisible(octaveKnob);
    addAndMakeVisible(tuningKnob);

    attachKnob(outputLevelKnob, p.apvts, ParameterID::outputLevel);
    attachKnob(octaveKnob,      p.apvts, ParameterID::octave);
    attachKnob(tuningKnob,      p.apvts, ParameterID::tuning);

    polyModeBox.addItemList({ "Mono", "Poly" }, 1);
    addAndMakeVisible(polyModeBox);
    polyModeAttachment = std::make_unique<juce::AudioProcessorValueTreeState::ComboBoxAttachment>(
        p.apvts, ParameterID::polyMode.getParamID(), polyModeBox);

    polyModeLabel.setText("VOICE", juce::dontSendNotification);
    polyModeLabel.setJustificationType(juce::Justification::centred);
    polyModeLabel.setColour(juce::Label::textColourId, Colors::labelText);
    polyModeLabel.setFont(juce::Font(11.0f));
    addAndMakeVisible(polyModeLabel);

    setSize(832, 460);
    // Note: resized() will position the preset browser
}

JX67AudioProcessorEditor::~JX67AudioProcessorEditor()
{
    stopTimer();
    setLookAndFeel(nullptr);
}

void JX67AudioProcessorEditor::timerCallback()
{
    int current = audioProcessor.getCurrentProgram();
    if (current != displayedProgram) {
        updatePresetDisplay();
    }
}

void JX67AudioProcessorEditor::updatePresetDisplay()
{
    displayedProgram = audioProcessor.getCurrentProgram();
    presetNameButton.setButtonText(audioProcessor.getProgramName(displayedProgram));
}

void JX67AudioProcessorEditor::loadPreset(int index)
{
    int numPresets = audioProcessor.getNumPrograms();
    if (numPresets == 0) return;

    // Wrap around
    if (index < 0) index = numPresets - 1;
    if (index >= numPresets) index = 0;

    audioProcessor.setCurrentProgram(index);
    updatePresetDisplay();
}

void JX67AudioProcessorEditor::showPresetMenu()
{
    juce::PopupMenu menu;
    int current = audioProcessor.getCurrentProgram();

    for (int i = 0; i < audioProcessor.getNumPrograms(); ++i) {
        menu.addItem(i + 1, audioProcessor.getProgramName(i), true, i == current);
    }

    menu.showMenuAsync(juce::PopupMenu::Options().withTargetComponent(&presetNameButton),
        [this](int result) {
            if (result > 0)
                loadPreset(result - 1);
        });
}

void JX67AudioProcessorEditor::drawSection(juce::Graphics& g, const juce::String& name,
                                             juce::Rectangle<int> bounds)
{
    // Panel background
    g.setColour(Colors::panelBg);
    g.fillRoundedRectangle(bounds.toFloat(), 6.0f);

    // Border
    g.setColour(Colors::panelBorder.withAlpha(0.5f));
    g.drawRoundedRectangle(bounds.toFloat().reduced(0.5f), 6.0f, 1.0f);

    // Header text
    g.setColour(Colors::headerText);
    g.setFont(juce::Font(12.0f, juce::Font::bold));
    g.drawText(name, bounds.getX() + sectionPadX, bounds.getY() + 6, bounds.getWidth() - 2 * sectionPadX, 16,
               juce::Justification::centredLeft);
}

void JX67AudioProcessorEditor::paint(juce::Graphics& g)
{
    g.fillAll(Colors::background);

    // Title
    g.setColour(Colors::accentPink);
    g.setFont(juce::Font(22.0f, juce::Font::bold));
    g.drawText("JX-67", 12, 8, 100, 28, juce::Justification::centredLeft);

    g.setColour(Colors::labelText.withAlpha(0.5f));
    g.setFont(juce::Font(11.0f));
    g.drawText("DIGITAL SYNTHESIZER", 80, 14, 200, 16, juce::Justification::centredLeft);

    // Draw all sections
    for (auto& s : sections)
        drawSection(g, s.name, s.bounds);
}

void JX67AudioProcessorEditor::resized()
{
    sections.clear();

    // Preset browser - right-aligned in the title bar
    {
        int pbRight = getWidth() - 12;
        int pbY = 8;
        int pbH = 26;
        int btnW = 28;
        int nameW = 200;

        nextPresetButton.setBounds(pbRight - btnW, pbY, btnW, pbH);
        presetNameButton.setBounds(pbRight - btnW - nameW - 2, pbY, nameW, pbH);
        prevPresetButton.setBounds(pbRight - btnW - nameW - 2 - btnW - 2, pbY, btnW, pbH);
    }

    // Layout constants
    int margin = 8;
    int row1Y = 42;
    int rowH = knobSize + sectionPadTop + sectionPadBot + 16;
    int row2Y = row1Y + rowH + sectionSpacing;
    int row3Y = row2Y + rowH + sectionSpacing;

    auto knobW = [](int n) { return n * (knobSize + knobSpacing) + 2 * sectionPadX - knobSpacing; };

    auto placeKnobs = [&](std::initializer_list<RotaryKnob*> knobs, int startX, int startY) {
        int kx = startX + sectionPadX;
        int ky = startY + sectionPadTop;
        for (auto* k : knobs) {
            k->setBounds(kx, ky, knobSize, knobSize + 16);
            kx += knobSize + knobSpacing;
        }
    };

    int x = margin;

    // Row 1: Oscillator (4) | Glide (2 + combo) | LFO (2)
    {
        // Oscillator
        int w = knobW(4);
        sections.push_back({ "OSCILLATOR", { x, row1Y, w, rowH } });
        placeKnobs({ &oscMixKnob, &oscTuneKnob, &oscFineKnob, &noiseKnob }, x, row1Y);
        x += w + sectionSpacing;

        // Glide
        w = knobW(3);
        sections.push_back({ "GLIDE", { x, row1Y, w, rowH } });
        placeKnobs({ &glideRateKnob, &glideBendKnob }, x, row1Y);
        int comboX = x + sectionPadX + 2 * (knobSize + knobSpacing);
        int comboY = row1Y + sectionPadTop;
        glideModeBox.setBounds(comboX, comboY + 20, knobSize, 24);
        glideModeLabel.setBounds(comboX, comboY + 46, knobSize, 16);
        x += w + sectionSpacing;

        // LFO
        w = knobW(2);
        sections.push_back({ "LFO / MOD", { x, row1Y, w, rowH } });
        placeKnobs({ &lfoRateKnob, &vibratoKnob }, x, row1Y);
    }

    x = margin;

    // Row 2: Filter (5) | Master (3 + combo)
    {
        int w = knobW(5);
        sections.push_back({ "FILTER", { x, row2Y, w, rowH } });
        placeKnobs({ &filterFreqKnob, &filterResoKnob, &filterEnvKnob, &filterLFOKnob, &filterVelocityKnob }, x, row2Y);
        x += w + sectionSpacing;

        w = knobW(4);
        sections.push_back({ "MASTER", { x, row2Y, w, rowH } });
        placeKnobs({ &outputLevelKnob, &octaveKnob, &tuningKnob }, x, row2Y);
        int comboX = x + sectionPadX + 3 * (knobSize + knobSpacing);
        int comboY = row2Y + sectionPadTop;
        polyModeBox.setBounds(comboX, comboY + 20, knobSize, 24);
        polyModeLabel.setBounds(comboX, comboY + 46, knobSize, 16);
    }

    x = margin;

    // Row 3: Filter Envelope (4) | Amp Envelope (4)
    {
        int w = knobW(4);
        sections.push_back({ "FILTER ENVELOPE", { x, row3Y, w, rowH } });
        placeKnobs({ &filterAttackKnob, &filterDecayKnob, &filterSustainKnob, &filterReleaseKnob }, x, row3Y);
        x += w + sectionSpacing;

        sections.push_back({ "AMP ENVELOPE", { x, row3Y, w, rowH } });
        placeKnobs({ &envAttackKnob, &envDecayKnob, &envSustainKnob, &envReleaseKnob }, x, row3Y);
    }
}
