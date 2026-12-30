model: color
description: color model

// R2G2B2A2 low-bit color mode with alpha transparency (2bit/component)
color_component:uint<b2> r'[0-9a-fA-F]
R:color_component
G:color_component
B:color_component
A:color_component
color: '#' R G B ?A
