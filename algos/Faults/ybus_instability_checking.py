import numpy as np
from tkinter import messagebox

def analyze_ybus_stability(ybus_matrix):
    threshold_max=1000
    threshold_mid=500
    cond_number = np.linalg.cond(ybus_matrix)

    if cond_number >= threshold_max:
        # messagebox.showwarning("Y-Bus Status", "The following Y Bus Matrix is severely Ill Conditioned.\nSo, slight modifications are applied\nClick 'OK' to continue...")
        ybus_matrix_1 = np.array(ybus_matrix)
        ybus_fixed = ybus_matrix_1 + np.diag([1+1j]*ybus_matrix_1.shape[0])
        return ybus_fixed
    elif cond_number < threshold_max and cond_number >= threshold_mid:
        # messagebox.showwarning("Y-Bus Status", "The following Y Bus Matrix is moderately Ill Conditioned.\nSo, slight modifications are applied\nClick 'OK' to continue...")
        ybus_matrix_1 = np.array(ybus_matrix)
        ybus_fixed = ybus_matrix_1 + np.diag([1+1j]*ybus_matrix_1.shape[0])
        return ybus_fixed
    elif cond_number < threshold_mid:
        return ybus_matrix
    else:
        return ybus_matrix


    # eigenvalues = np.linalg.eigvals(ybus_matrix)

    # stability = "Stable" if cond_number < threshold_max else "Ill-Conditioned"

    # result = {
    #     "Condition Number": cond_number,
    #     "Stability": stability,
    #     "Eigenvalues": eigenvalues
    # }

    # return result
