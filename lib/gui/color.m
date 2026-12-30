model: color
description: color model

// R4G4B4A4 low-bit color mode with alpha transparency (4bit/component)
color_component:uint<b4> r'[0-9a-fA-F]
R:color_component
G:color_component
B:color_component
A:color_component
color: '#' R G B ?A
