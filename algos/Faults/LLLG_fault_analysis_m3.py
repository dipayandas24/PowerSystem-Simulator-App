import numpy as np
import ybus_instability_checking as ic


def lllg_fault_analysis_process(n_bus, V_pre_fault, Ybus, fault_bus, Zf):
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
    
    # V_pre_fault = np.ones(n_bus, dtype=complex)
    print("\nPre-fault Voltages:")
    for i, v in enumerate(V_pre_fault):
        print(f"Bus {i+1}: {v:.4f} pu")
    
    Zkk = Zbus[fault_bus, fault_bus]
    If = V_pre_fault[fault_bus] / (Zkk + Zf)
    print(f"\nFault current at Bus {fault_bus+1}: {If:.4f} pu")

    If_vector = np.zeros(n_bus, dtype=complex)
    If_vector[fault_bus] = If
    
    # V_post_fault = Zbus @ If_vector
    # V_post_fault = (Zbus @ -If_vector)
    # V_post_fault = V_pre_fault - Zbus @ If_vector
    V_post_fault = V_pre_fault - (Zbus[:, fault_bus] * If)
    
    print("\nPost-fault Voltages:")
    for i, v in enumerate(V_post_fault):
        print(f"Bus {i+1}: {v:.4f} pu")
    
    
    return If, V_post_fault



def phase_components_during_symmetrical_lllg_fault(n_bus, V_pre_fault, Ybus, fault_bus, Zf):
    I_Fault, V_Post_Fault = lllg_fault_analysis_process(n_bus, V_pre_fault, Ybus, fault_bus, Zf)
    a = -0.5 + 0.866j
    a2 = -0.5 - 0.866j
    
    A = np.array([[1, 1, 1], [1, a2, a], [1, a, a2]])
    A_inv = (1/3) * np.array([[1, 1, 1], [1, a, a2], [1, a2, a]])

    Va = V_Post_Fault[fault_bus]
    Vb = V_Post_Fault[fault_bus] * a2
    Vc = V_Post_Fault[fault_bus] * a
    print(f"Va: {Va:.4f}\nVb: {Vb:.4f}\nVc: {Vc:.4f}")

    V_postfault_ph = np.array([Va, Vb, Vc])

    V_seq = np.dot(A_inv, V_postfault_ph)

    V0, V1, V2 = V_seq[0], V_seq[1], V_seq[2]
    print(f"Zero Sequence Voltage V0: {V0:.4f}")
    print(f"Positive Sequence Voltage V1: {V1:.4f}")
    print(f"Negative Sequence Voltage V2: {V2:.4f}")

    # I_seq = np.dot(np.linalg.inv(Ybus), V_seq)
    I_seq = Ybus[fault_bus, fault_bus] * V_seq

    I0, I1, I2 = I_seq[0], I_seq[1], I_seq[2]
    print(f"Zero Sequence Fault Current I0: {I0:.4f}")
    print(f"Positive Sequence Fault Current I1: {I1:.4f}")
    print(f"Negative Sequence Fault Current I2: {I2:.4f}")

    I_ph = np.dot(A, I_seq)

    Ia, Ib, Ic = I_ph[0], I_ph[1], I_ph[2]
    print(f"Ia: {Ia:.4f}\nIb: {Ib:.4f}\nIc: {Ic:.4f}")


    return Va, Vb, Vc, Ia, Ib, Ic, V0, V1, V2, I0, I1, I2

