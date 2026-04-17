#!/bin/bash
set -e

PLUGIN_ID="org.mcard.activeappgrouper"
OUTPUT="ActiveAppGrouper.plasmoid"

# Clean previous build
rm -f "$OUTPUT"

# Package the widget (zip of metadata.json + contents/)
zip -r "$OUTPUT" metadata.json contents/

echo "Built: $OUTPUT"
echo ""
echo "Install:  kpackagetool6 -t Plasma/Applet -i $OUTPUT"
echo "Update:   kpackagetool6 -t Plasma/Applet -u $OUTPUT"
echo "Remove:   kpackagetool6 -t Plasma/Applet -r $PLUGIN_ID"
