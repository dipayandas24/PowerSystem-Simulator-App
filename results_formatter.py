"""
Results formatter for displaying Newton Raphson load flow results
"""
import numpy as np

class ResultsFormatter:
    """Format and display load flow analysis results"""
    
    @staticmethod
    def format_results(iterations, V, theta, P_slack, Q_slack, P_loss, Q_loss, 
                       Ybus, P_calc, Q_calc):
        """
        Format Newton Raphson results into readable output
        
        Args:
            iterations: Number of iterations to converge
            V: Final bus voltages (p.u.)
            theta: Final bus angles (radians)
            P_slack: Slack bus active power
            Q_slack: Slack bus reactive power
            P_loss: Total active power loss
            Q_loss: Total reactive power loss
            Ybus: Admittance matrix
            P_calc: Calculated active powers
            Q_calc: Calculated reactive powers
            
        Returns:
            formatted_text: String with formatted results
        """
        output = []
        output.append("="*70)
        output.append(f"Number of iterations: {iterations}")
        output.append("="*70)
        output.append("")
        
        # Complex Bus Voltages
        output.append("Complex Bus Voltages (in p.u.):")
        V_complex = []
        for i, (v, t) in enumerate(zip(V, theta)):
            real_part = v * np.cos(t)
            imag_part = v * np.sin(t)
            V_complex.append(complex(real_part, imag_part))
            sign = '+' if imag_part >= 0 else '-'
            output.append(f"  Bus {i+1}: {real_part:.4f} {sign} {abs(imag_part):.4f}j")
        
        output.append("")
        
        # Bus Voltages with Phase Angles
        output.append("Bus Voltages with Phase Angles:")
        for i, (v, t) in enumerate(zip(V, theta)):
            angle_deg = np.degrees(t)
            output.append(f"  Bus {i+1}: {v:.4f} p.u.  ∠ {angle_deg:.4f}°")
        
        output.append("")
        
        # Power Flows (Placeholder - would need line info)
        output.append("Bus Powers:")
        output.append(f"  Slack Bus Power (P, Q): {P_slack:.4f}, {Q_slack:.4f} p.u.")
        output.append(f"  Total Active Power Loss: {P_loss:.4f} p.u.")
        output.append(f"  Total Reactive Power Loss: {Q_loss:.4f} p.u.")
        
        output.append("")
        
        # Bus Power Injections
        output.append("Bus Power Injections (Calculated):")
        for i in range(len(P_calc)):
            output.append(f"  Bus {i+1}: P = {P_calc[i]:.4f} p.u., Q = {Q_calc[i]:.4f} p.u.")
        
        output.append("")
        output.append("="*70)
        
        return "\n".join(output)
    
    @staticmethod
    def format_error(error_msg):
        """Format error message"""
        return f"ERROR: {error_msg}"
