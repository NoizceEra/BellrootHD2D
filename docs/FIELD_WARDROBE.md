# Field Wardrobe

Press **V** to open Field Styles. Select a regional preset or independently change
top, pants, feet, headwear, face, mouth, and staff skin. On touch screens use
the existing Wardrobe button. Use Classic Wardrobe to keep the previous gear and
dye controls. Field Styles are cosmetic and use the existing save data; they don't
change armor, weapon stats, or item ownership.

Hollow Harvest, the Bellward Greathelm and the Hushwood Hood temporarily conceal
face and mouth choices. Removing a closed headpiece reveals those choices again.
The three staff skins apply only while a staff is equipped.

All 22 pieces were modeled in Blender without an image generator. Regenerate
1200 × 640 color and depth sheets (15 motion frames × eight facings) with:
\`\`\`sh
blender -b --factory-startup -P tools/render_field_wardrobe.py
\`\`\`
Supply \`-- cast\`, \`-- melee\`, \`-- heavy\`, or \`-- shoot\` for just one pose set.
Each group is rendered in its own orthographic tile with its native camera depth.
The compositor layers those sheets over the stock frog rig, substituting the
headless stock body strip only when a full-coverage piece is selected.
