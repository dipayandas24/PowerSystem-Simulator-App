# Vidyutik Urja Prabaha

A lightweight power system app providing load-flow, fault and contingency analysis tools.

## Setup

- Use Python 3.10+.
- Create and activate a virtual environment:

```bash
python3 -m venv venv
source venv/bin/activate
```

- Install dependencies:

```bash
pip install -r requirements.txt
```

## Run

```bash
python3 main.py
```

## Features

- **Load Flow Analysis** – Newton-Raphson algorithm for bus voltages and power flow.
- **Fault Analysis** – Multi-phase fault types (LLL, LLLG, LG, LL, LLG, open circuit).
- **Contingency Analysis** – Auto-detect disconnected components; visual highlighting.
- **Interactive Canvas** – Drag-and-drop components, zoom/pan, real-time circuit editing.
- **Component Library** – 7 component types: BusBar, Generator, Load, Transmission-Line, Transformer, Wind-Generator, Solar-PV-Module, Fault.

## Notes

- Make sure you have **Python 3.10+** installed.
- NumPy and Pillow are required for numerical computations and image handling.
- Right-click components for properties; middle-click to connect. Scroll for zoom. Middle click drag to pan.
- Contingency Mode toggle in right panel auto-triggers analysis on deletion.
- Results display in bottom output pane with formatted tables.
