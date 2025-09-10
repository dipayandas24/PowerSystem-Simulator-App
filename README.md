# Power System Simulator

A Python-based application for simulating and analyzing power systems.  
Built with [Kivy](https://kivy.org/) for the UI and packaged with Buildozer for mobile deployment.

---

## Setup & Installation

1. **Clone the repository**
   ```bash
   git clone <https://github.com/dipayandas24/PowerSystem-Simulator-App.git>
   cd <PowerSystem-Simulator-App>
   ```

2. **Create & activate a virtual environment**
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate   # On Linux/Mac
   .venv\Scripts\activate      # On Windows
   ```

3. **Install dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Run the application**
   ```bash
   python3 main.py
   ```

---

---

## Features
- Power system simulation engine (`engine/`).
- Kivy-based interactive UI (`ui/`).
- Ready for mobile packaging with Buildozer.

---

## Notes
- Make sure you have **Python 3.8+** installed.
- For Android deployment, use Buildozer inside a Linux environment.
