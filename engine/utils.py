import numpy as np

def format_voltages_polar(V: np.ndarray) -> str:
    lines = []
    for k, z in enumerate(V, start=1):
        mag = abs(z)
        ang = np.angle(z) 
        lines.append(f"Bus {k}: |V|={mag:.6f}, θ={ang:.6f} rad")
    return "\n".join(lines)
