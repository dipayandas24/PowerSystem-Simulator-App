import numpy as np

def newton_raphson_load_flow(Ybus, V, theta, P, Q, slack_bus, pv_buses, pq_buses, tol=1e-6, max_iter=1000):
    n = len(V)
    slack_bus_idx = [bus - 1 for bus in slack_bus]
    pv_buses_idx = [bus - 1 for bus in pv_buses]
    pq_buses_idx = [bus - 1 for bus in pq_buses]

    P_mismatch = np.zeros(n)
    Q_mismatch = np.zeros(n)

    for iteration in range(max_iter):
        P_calc = np.zeros(n)
        Q_calc = np.zeros(n)
        for i in range(n):
            for j in range(n):
                P_calc[i] += V[i] * V[j] * (np.real(Ybus[i, j]) * np.cos(theta[i] - theta[j]) + np.imag(Ybus[i, j]) * np.sin(theta[i] - theta[j]))
                Q_calc[i] += V[i] * V[j] * (np.real(Ybus[i, j]) * np.sin(theta[i] - theta[j]) - np.imag(Ybus[i, j]) * np.cos(theta[i] - theta[j]))

        P_mismatch = P - P_calc
        Q_mismatch = Q - Q_calc

        mismatch = np.hstack((P_mismatch[np.setdiff1d(range(n), slack_bus_idx)],
                              Q_mismatch[pq_buses_idx]))

        if np.max(np.abs(mismatch)) < tol:
            print(f"Converged in {iteration} iterations.")
            break

        J1 = np.zeros((n-1, n-1))
        J2 = np.zeros((n-1, len(pq_buses_idx)))
        J3 = np.zeros((len(pq_buses_idx), n-1))
        J4 = np.zeros((len(pq_buses_idx), len(pq_buses_idx)))

        M = np.setdiff1d(range(n), slack_bus_idx)
        N = pq_buses_idx

        # J1  (dP/dtheta)
        for i in range(len(M)):
            for j in range(len(M)):
                if M[i] == M[j]:
                    J1[i, j] = -Q_calc[M[i]] - (V[M[i]]**2 * np.imag(Ybus[M[i], M[i]]))
                else:
                    J1[i, j] = V[M[i]] * V[M[j]] * (np.real(Ybus[M[i], M[j]]) * np.sin(theta[M[i]] - theta[M[j]]) - np.imag(Ybus[M[i], M[j]]) * np.cos(theta[M[i]] - theta[M[j]]))

        # J2  (dP/dV)
        for i in range(len(M)):
            for j in range(len(N)):
                if M[i] == N[j]:
                    J2[i, j] = (P_calc[M[i]] / V[M[i]]) + (V[M[i]] * np.real(Ybus[M[i], M[i]]))
                else:
                    J2[i, j] = V[M[i]] * (np.real(Ybus[M[i], N[j]]) * np.cos(theta[M[i]] - theta[N[j]]) + np.imag(Ybus[M[i], N[j]]) * np.sin(theta[M[i]] - theta[N[j]]))

        # J3  (dQ/dtheta)
        for i in range(len(N)):
            for j in range(len(M)):
                if N[i] == M[j]:
                    J3[i, j] = P_calc[N[i]] - (V[N[i]]**2 * np.real(Ybus[N[i], N[i]]))
                else:
                    J3[i, j] = V[N[i]] * V[M[j]] * (np.real(Ybus[N[i], M[j]]) * np.cos(theta[N[i]] - theta[M[j]]) + np.imag(Ybus[N[i], M[j]]) * np.sin(theta[N[i]] - theta[M[j]]))

        # J4  (dQ/dV)
        for i in range(len(N)):
            for j in range(len(N)):
                if N[i] == N[j]:
                    J4[i, j] = (Q_calc[N[i]] / V[N[i]]) - (V[N[i]] * np.imag(Ybus[N[i], N[i]]))
                else:
                    J4[i, j] = V[N[i]] * (np.real(Ybus[N[i], N[j]]) * np.sin(theta[N[i]] - theta[N[j]]) - np.imag(Ybus[N[i], N[j]]) * np.cos(theta[N[i]] - theta[N[j]]))

        # Jacobian Matrix
        J = np.vstack((np.hstack((J1, J2)), 
                       np.hstack((J3, J4))))

        delta = np.dot(np.linalg.inv(J), mismatch)

        theta[np.setdiff1d(range(n), slack_bus_idx)] += delta[:n-1]
        V[pq_buses_idx] += delta[n-1:]

    P_slack = P_calc[slack_bus_idx[0]]
    Q_slack = Q_calc[slack_bus_idx[0]]

    P_loss = np.sum(P_calc) - np.sum(P)
    Q_loss = np.sum(Q_calc) - np.sum(Q)

    return iteration, V, theta, P_slack, Q_slack, P_loss, Q_loss


Ybus = np.array([[3-9j, -2+6j, -1+3j, 0], 
                 [-2+6j, 3.67-11j, -0.67+2j, -1+3j], 
                 [-1+3j, -0.67+2j, 3.67-11j, -2+6j], 
                 [0, -1+3j, -2+6j, 3-9j]])
V = np.array([1.04, 1.04, 1, 1], dtype=float)
theta = np.array([0, 0, 0, 0], dtype=float)
P = np.array([0, 0.5, -1.0, 0.3], dtype=float)
Q = np.array([0, 0, 0.5, -0.1], dtype=float)
slack_bus = [1]
pv_buses = [2]
pq_buses = [3, 4]

iters, V_final, theta_final, P_slack, Q_slack, P_loss, Q_loss = newton_raphson_load_flow(Ybus, V, theta, P, Q, slack_bus, pv_buses, pq_buses)

V_complex = [complex(v*np.cos(t), v*np.sin(t)) for v, t in zip(V_final, theta_final)]

def format_complex(z):
    return f"{z.real:.4f} {'-' if z.imag < 0 else '+'} {abs(z.imag):.4f}j"

print("Final Iteration: ", iters)
print("Final Bus Voltages:", V_final)
print("Final Phase Angles:", np.degrees(theta_final))
print("Final Bus Voltages (in complex format):---")
print(", ".join(format_complex(v) for v in V_complex))
print("Slack Bus Power (P, Q):", P_slack, Q_slack)
print("Power Flow Losses (P, Q):", P_loss, Q_loss)

# print(f"Slack Bus Power (P, Q): {P_slack+1j*Q_slack}")