import numpy as np
import ybus_instability_checking as ic

def lg_fault_analysis(n_bus, V_pre, Ybus, fault_bus, Zf):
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
    If = (3 * Vf) / (Z0 + Z1 + Z2 + (3 * Zf))  # Sequence current
    fault_current = If
    Ia = If
    Ib = 0
    Ic = 0

    # Update all bus voltages
    # post_fault_voltages = V_pre - (Zbus[:, fault_bus] * fault_current)
    post_fault_voltages = (Zbus[:, fault_bus] * fault_current)

    Ia1, Ia2, Ia0 = If/3, If/3, If/3

    Va1 = Vf - (Ia1 * Z1)
    Va2 = - (Ia2 * Z2)
    Va0 = - (Ia0 * Z0)

    a = -0.5 + 0.866j
    a2 = -0.5 - 0.866j

    # Va = Va0 + Va1 + Va2
    Va = Ia * Zf
    Vb = Va0 + (a2*Va1) + (a*Va2)
    Vc = Va0 + (a*Va1) + (a2*Va2)

    return (fault_bus + 1), Ia, Ib, Ic, Va, Vb, Vc, Ia1, Ia2, Ia0, Va1, Va2, Va0, post_fault_voltages

    # return {
    #     "Fault_Current": fault_current,
    #     "Fault_Bus": fault_bus,
    #     "Phase_Voltages_at_Fault": {
    #         "Va": Vf - If * Z1,
    #         "Vb": Vf - If * Z2,
    #         "Vc": Vf - If * Z0,
    #     },
    #     "Post_Fault_Bus_Voltages": post_fault_voltages
    # }
    