import numpy as np
import ybus_instability_checking as ic

def llg_fault_analysis(n_bus, V_pre, Ybus, fault_bus, Zf):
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
    Z_eq = Z1 + ((Z2 * (Z0 + 3 * Zf)) / (Z2 + Z0 + 3 * Zf))
    Ia1 = Vf / Z_eq
    Ia2 = -Ia1 * ((Z0 + 3 * Zf) / (Z2 + Z0 + 3 * Zf))
    Ia0 = -Ia1 * ((Z2) / (Z2 + Z0 + 3 * Zf))
    # Ia2 = Ia1 * ((Z0 + 3 * Zf) / (Z2 + Z0 + 3 * Zf))
    # Ia0 = Ia1 * ((Z2) / (Z2 + Z0 + 3 * Zf))
    Va1 = Vf - (Ia1 * Z1)
    # Va2 = Va0 = Va1
    Va2 = -Ia2 * Z2
    Va0 = -Ia0 * Z0
    # Ia2 = -(Va2/Z2)
    # Ia0 = -(Va0/Z0)
    If = 3 * Ia0
    In = 3 * Ia0

    post_fault_voltages = (Zbus[:, fault_bus] * (-If))    #************ERROR__CHECK************#
    # post_fault_voltages = V_pre - (Zbus[:, fault_bus] * (-If))    #************ERROR__CHECK************#
    # post_fault_voltages = V_pre - Zbus[:, fault_bus] * If

    # Va = 3 * Va1
    Va = Va0 + Va1 + Va2
    Vb = Vc = 0

    a = -0.5 + 0.866j
    a2 = -0.5 - 0.866j

    # Ia = Ia0 + Ia1 + Ia2
    Ia = 0
    Ib = Ia0 + (a2 * Ia1) + (a * Ia2)
    Ic = Ia0 + (a * Ia1) + (a2 * Ia2)

    print(Ia0 + Ia1 + Ia2)

    return (fault_bus + 1), Ia, Ib, Ic, Va, Vb, Vc, post_fault_voltages

    # return {
    #     "Fault_Current": If,
    #     "Fault_Bus": fault_bus,
    #     "Phase_Currents": {
    #         "Ia": 0,
    #         "Ib": If,
    #         "Ic": If,
    #     },
    #     "Post_Fault_Bus_Voltages": post_fault_voltages
    # }
