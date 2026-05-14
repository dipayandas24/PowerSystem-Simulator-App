import numpy as np
import ybus_instability_checking as ic

def one_phase_open_fault(n_bus, V_pre, Ybus, fault_bus):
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

    a = -0.5 + 0.866j
    a2 = -0.5 - 0.866j

    Va = V_pre[fault_bus]
    Vb = V_pre[fault_bus] * a2
    Vc = V_pre[fault_bus] * a

    # Assuming minimal change across the system
    post_fault_voltages = V_pre.copy()

    Ia = 0
    Ib = Vb * Ybus[fault_bus, fault_bus]
    Ic = Vc * Ybus[fault_bus, fault_bus]

    Vaad = Va
    Vbbd = Vccd = 0

    return "A", (fault_bus + 1), Ia, Ib, Ic, Va, Vb, Vc, Vaad, Vbbd, Vccd, post_fault_voltages

    # return {
    #     "Open_Phase": "A",
    #     "Phase_Voltages_at_Fault": {"Va": Va, "Vb": Vb, "Vc": Vc},
    #     "Post_Fault_Bus_Voltages": post_fault_voltages,
    #     "Note": "Phase A open, no current"
    # }
