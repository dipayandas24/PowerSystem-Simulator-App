import numpy as np
import time

def gauss_seidel_load_flow_analysis(
    Y_bus, V, V_ini, P, Q, slack_bus, pv_buses, pq_buses, tolerance=1e-6, max_iter=100
):
    tic = time.time()
    slack_bus = [x - 1 for x in slack_bus]
    pv_buses  = [x - 1 for x in pv_buses]
    pq_buses  = [x - 1 for x in pq_buses]
    n = len(V)

    itr = 0
    for itr in range(max_iter):
        V_prev = V.copy()
        for i in range(n):
            if i in slack_bus:
                continue
            sum_yv = np.sum(Y_bus[i] * V)

            if i in pv_buses:
                Q[i] = -np.imag(np.conj(V[i]) * sum_yv)
                V[i] = (1 / Y_bus[i, i]) * ((P[i] - 1j * Q[i]) / np.conj(V[i]) - sum_yv + Y_bus[i, i] * V[i])
                # safer angle
                del_rad = np.arctan2(np.imag(V[i]), np.real(V[i]))
                V[i] = V_ini[i]*np.cos(del_rad) + 1j*V_ini[i]*np.sin(del_rad)

            if i in pq_buses:
                V[i] = (1 / Y_bus[i, i]) * ((P[i] - 1j * Q[i]) / np.conj(V[i]) - sum_yv + Y_bus[i, i] * V[i])

        if np.allclose(V, V_prev, atol=tolerance):
            break

    elapsed_time = time.time() - tic
    return (itr + 1), V, elapsed_time
