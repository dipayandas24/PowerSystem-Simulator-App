import numpy as np
import ybus_instability_checking as ic

def ll_fault_analysis(n_bus, V_pre, Ybus, fault_bus, Zf):
    print("Ybus Matrix:\n", Ybus)

    if np.linalg.det(Ybus) != 0:
        yb = ic.analyze_ybus_stability(Ybus)
        Zbus = np.linalg.inv(yb)
    else:
        try:
            yb = ic.analyze_ybus_stability(Ybus)
            Zbus = np.linalg.inv(yb)
        except:
            Zbus = np.ones((n_bus, n_bus), dtype=complex)  #************ERROR__CHECK************#
    print("\nZbus Matrix:\n", Zbus)

    Z1 = Zbus[fault_bus, fault_bus]
    Z2 = Z1
    Z0 = 2*Z1
    Vf = V_pre[fault_bus]
    # If = (-1j * np.sqrt(3) * Vf) / (Z1 + Z2 + Zf)  # Fault current between B and C
    If = (np.sqrt(3) * Vf) / (Z1 + Z2 + Zf)  # Fault current between B and C

    # Update all bus voltages
    post_fault_voltages = (Zbus[:, fault_bus] * (If))    #************ERROR__CHECK************#
    # post_fault_voltages = V_pre - (Zbus[:, fault_bus] * (If))    #************ERROR__CHECK************#
    # post_fault_voltages = V_pre - (Zbus[:, fault_bus] * (-If))    #************ERROR__CHECK************#
    # post_fault_voltages = V_pre - Zbus[:, fault_bus] * If

    Ia = 0
    Ib = If
    Ic = -If

    a = -0.5 + 0.866j
    a2 = -0.5 - 0.866j

    Ia1 = (Ia + (a*Ib) + (a2*Ic)) / 3
    Ia2 = (Ia + (a2*Ib) + (a*Ic)) / 3
    Ia0 = (Ia + Ib + Ic) / 3

    # Va1 = Z1*Ia1
    Va2 = Z2*Ia2
    # Va2 = Va1
    Va1 = Va2
    Va0 = Z0*Ia0

    Va = Va0 + Va1 + Va2
    Vb = Va0 + (a2*Va1) + (a*Va2)
    Vc = Va0 + (a*Va1) + (a2*Va2)

    return (fault_bus + 1), Ia, Ib, Ic, Va, Vb, Vc, post_fault_voltages

