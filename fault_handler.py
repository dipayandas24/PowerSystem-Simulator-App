"""
Fault Analysis Handler - Integrates fault analysis with the main app
Handles all types of fault analysis: LLL, LLLG, LG, LL, LLG, 1-ph OPEN, 2-ph OPEN
"""
import numpy as np
import sys
import os

# Add Faults directory to path
faults_path = os.path.join(os.path.dirname(__file__), 'algos', 'Faults')
if faults_path not in sys.path:
    sys.path.insert(0, faults_path)

# Import fault analysis modules with proper aliases
try:
    import LG_fault_analysis_m2 as lgfa
    import LL_fault_analysis_m2 as llfa
    import LLG_fault_analysis_m2 as llgfa
    import LLL_fault_analysis_m3 as lllfa
    import LLLG_fault_analysis_m3 as lllgfa
    import one_ph_conductor_open_fault_analysis_m1 as ocofa
    import two_ph_conductor_open_fault_analysis_m1 as tcofa
except ImportError as e:
    print(f"Warning: Could not import fault analysis modules: {e}")
    lgfa = llfa = llgfa = lllfa = lllgfa = ocofa = tcofa = None


class FaultHandler:
    """Handles fault analysis for power systems"""
    
    def __init__(self, circuit_handler):
        """
        Initialize fault handler with circuit data
        
        Args:
            circuit_handler: CircuitHandler instance with circuit data
        """
        self.circuit_handler = circuit_handler
        self.results = {}
    
    def compute_ybus_and_zbus(self, n_buses):
        """
        Compute Ybus and Zbus matrices
        
        Returns:
            Ybus: Admittance matrix
            Zbus: Impedance matrix
        """
        try:
            # Build Ybus from circuit handler
            Ybus = self.circuit_handler.build_ybus(n_buses)
            
            # Check Ybus stability
            if np.linalg.det(Ybus) != 0:
                try:
                    Zbus = np.linalg.inv(Ybus)
                except np.linalg.LinAlgError:
                    # If inversion fails, create identity-like matrix
                    Zbus = np.ones((n_buses, n_buses), dtype=complex) * 0.1
            else:
                # If singular, use pseudoinverse
                Zbus = np.linalg.pinv(Ybus)
            
            return Ybus, Zbus
            
        except Exception as e:
            print(f"Error computing Ybus/Zbus: {e}")
            raise
    
    def get_pre_fault_voltages(self, n_buses):
        """Get pre-fault bus voltages"""
        V, theta, P, Q, slack_bus, pv_buses, pq_buses = \
            self.circuit_handler.get_bus_data(n_buses)
        
        # Convert to complex voltages
        V_complex = np.array([V[i] * (np.cos(theta[i]) + 1j * np.sin(theta[i])) 
                              for i in range(n_buses)], dtype=complex)
        
        return V_complex
    
    def get_fault_bus_and_impedance(self):
        """Extract fault bus and impedance from fault component"""
        fault_bus = 0
        fault_impedance = 0.001  # Default small impedance
        
        # Look for fault component in draggable_items
        for item, info in self.circuit_handler.draggable_items.items():
            if info['name'] == 'Fault':
                fault_bus = info['id']
                params = info.get('params', {})
                # Extract impedance from fault parameters
                fault_impedance = float(params.get('Impedance (Ω)', '0.001'))
                break
        
        if fault_bus == 0:
            raise ValueError("No Fault component found in circuit. Please add a Fault component.")
        
        return fault_bus, fault_impedance
    
    def run_lll_fault(self, n_buses, fault_bus, fault_impedance):
        """Run symmetrical 3-phase fault analysis"""
        V_pre = self.get_pre_fault_voltages(n_buses)
        Ybus, Zbus = self.compute_ybus_and_zbus(n_buses)
        
        # Ensure fault_bus is 0-indexed
        fault_bus_idx = fault_bus - 1 if isinstance(fault_bus, int) else 0
        
        try:
            If_lll, V_post_lll = lllfa.lll_fault_analysis_process(
                n_buses, V_pre, Ybus, fault_bus_idx, fault_impedance
            )
            
            Va_lll, Vb_lll, Vc_lll, Ia_lll, Ib_lll, Ic_lll, V0_lll, V1_lll, V2_lll, \
            I0_lll, I1_lll, I2_lll = lllfa.phase_components_during_symmetrical_lll_fault(
                n_buses, V_pre, Ybus, fault_bus_idx, fault_impedance
            )
            
            return {
                'fault_current': If_lll,
                'post_fault_voltages': V_post_lll,
                'Va': Va_lll, 'Vb': Vb_lll, 'Vc': Vc_lll,
                'Ia': Ia_lll, 'Ib': Ib_lll, 'Ic': Ic_lll,
                'V0': V0_lll, 'V1': V1_lll, 'V2': V2_lll,
                'I0': I0_lll, 'I1': I1_lll, 'I2': I2_lll
            }
        except Exception as e:
            print(f"Error in LLL fault analysis: {e}")
            raise
    
    def run_lllg_fault(self, n_buses, fault_bus, fault_impedance):
        """Run symmetrical 3-phase to ground fault analysis"""
        V_pre = self.get_pre_fault_voltages(n_buses)
        Ybus, Zbus = self.compute_ybus_and_zbus(n_buses)
        
        fault_bus_idx = fault_bus - 1 if isinstance(fault_bus, int) else 0
        
        try:
            If_lllg, V_post_lllg = lllgfa.lllg_fault_analysis_process(
                n_buses, V_pre, Ybus, fault_bus_idx, fault_impedance
            )
            
            Va_lllg, Vb_lllg, Vc_lllg, Ia_lllg, Ib_lllg, Ic_lllg, V0_lllg, V1_lllg, V2_lllg, \
            I0_lllg, I1_lllg, I2_lllg = lllgfa.phase_components_during_symmetrical_lllg_fault(
                n_buses, V_pre, Ybus, fault_bus_idx, fault_impedance
            )
            
            return {
                'fault_current': If_lllg,
                'post_fault_voltages': V_post_lllg,
                'Va': Va_lllg, 'Vb': Vb_lllg, 'Vc': Vc_lllg,
                'Ia': Ia_lllg, 'Ib': Ib_lllg, 'Ic': Ic_lllg,
                'V0': V0_lllg, 'V1': V1_lllg, 'V2': V2_lllg,
                'I0': I0_lllg, 'I1': I1_lllg, 'I2': I2_lllg
            }
        except Exception as e:
            print(f"Error in LLLG fault analysis: {e}")
            raise
    
    def run_lg_fault(self, n_buses, fault_bus, fault_impedance):
        """Run line-to-ground fault analysis"""
        V_pre = self.get_pre_fault_voltages(n_buses)
        Ybus, Zbus = self.compute_ybus_and_zbus(n_buses)
        
        fault_bus_idx = fault_bus - 1 if isinstance(fault_bus, int) else 0
        
        try:
            fault_bus_ret, Ia_lg, Ib_lg, Ic_lg, Va_lg, Vb_lg, Vc_lg, \
            Ia1_lg, Ia2_lg, Ia0_lg, Va1_lg, Va2_lg, Va0_lg, V_post_lg = \
            lgfa.lg_fault_analysis(n_buses, V_pre, Ybus, fault_bus_idx, fault_impedance)
            
            return {
                'fault_bus': fault_bus_ret,
                'Ia': Ia_lg, 'Ib': Ib_lg, 'Ic': Ic_lg,
                'Va': Va_lg, 'Vb': Vb_lg, 'Vc': Vc_lg,
                'Ia1': Ia1_lg, 'Ia2': Ia2_lg, 'Ia0': Ia0_lg,
                'Va1': Va1_lg, 'Va2': Va2_lg, 'Va0': Va0_lg,
                'post_fault_voltages': V_post_lg
            }
        except Exception as e:
            print(f"Error in LG fault analysis: {e}")
            raise
    
    def run_ll_fault(self, n_buses, fault_bus, fault_impedance):
        """Run line-to-line fault analysis"""
        V_pre = self.get_pre_fault_voltages(n_buses)
        Ybus, Zbus = self.compute_ybus_and_zbus(n_buses)
        
        fault_bus_idx = fault_bus - 1 if isinstance(fault_bus, int) else 0
        
        try:
            fault_bus_ret, Ia_ll, Ib_ll, Ic_ll, Va_ll, Vb_ll, Vc_ll, V_post_ll = \
            llfa.ll_fault_analysis(n_buses, V_pre, Ybus, fault_bus_idx, fault_impedance)
            
            return {
                'fault_bus': fault_bus_ret,
                'Ia': Ia_ll, 'Ib': Ib_ll, 'Ic': Ic_ll,
                'Va': Va_ll, 'Vb': Vb_ll, 'Vc': Vc_ll,
                'post_fault_voltages': V_post_ll
            }
        except Exception as e:
            print(f"Error in LL fault analysis: {e}")
            raise
    
    def run_llg_fault(self, n_buses, fault_bus, fault_impedance):
        """Run line-to-line to ground fault analysis"""
        V_pre = self.get_pre_fault_voltages(n_buses)
        Ybus, Zbus = self.compute_ybus_and_zbus(n_buses)
        
        fault_bus_idx = fault_bus - 1 if isinstance(fault_bus, int) else 0
        
        try:
            fault_bus_ret, Ia_llg, Ib_llg, Ic_llg, Va_llg, Vb_llg, Vc_llg, V_post_llg = \
            llgfa.llg_fault_analysis(n_buses, V_pre, Ybus, fault_bus_idx, fault_impedance)
            
            return {
                'fault_bus': fault_bus_ret,
                'Ia': Ia_llg, 'Ib': Ib_llg, 'Ic': Ic_llg,
                'Va': Va_llg, 'Vb': Vb_llg, 'Vc': Vc_llg,
                'post_fault_voltages': V_post_llg
            }
        except Exception as e:
            print(f"Error in LLG fault analysis: {e}")
            raise
    
    def run_1ph_open_fault(self, n_buses, fault_bus):
        """Run single-phase conductor open fault analysis"""
        V_pre = self.get_pre_fault_voltages(n_buses)
        Ybus, Zbus = self.compute_ybus_and_zbus(n_buses)
        
        fault_bus_idx = fault_bus - 1 if isinstance(fault_bus, int) else 0
        
        try:
            faulty_phase, fault_bus_ret, Ia_oco, Ib_oco, Ic_oco, \
            Va_oco, Vb_oco, Vc_oco, Vaad_oco, Vbbd_oco, Vccd_oco, V_post_oco = \
            ocofa.one_phase_open_fault(n_buses, V_pre, Ybus, fault_bus_idx)
            
            return {
                'faulty_phase': faulty_phase,
                'fault_bus': fault_bus_ret,
                'Ia': Ia_oco, 'Ib': Ib_oco, 'Ic': Ic_oco,
                'Va': Va_oco, 'Vb': Vb_oco, 'Vc': Vc_oco,
                'Vaad': Vaad_oco, 'Vbbd': Vbbd_oco, 'Vccd': Vccd_oco,
                'post_fault_voltages': V_post_oco
            }
        except Exception as e:
            print(f"Error in 1-ph OPEN fault analysis: {e}")
            raise
    
    def run_2ph_open_fault(self, n_buses, fault_bus):
        """Run two-phase conductor open fault analysis"""
        V_pre = self.get_pre_fault_voltages(n_buses)
        Ybus, Zbus = self.compute_ybus_and_zbus(n_buses)
        
        fault_bus_idx = fault_bus - 1 if isinstance(fault_bus, int) else 0
        
        try:
            faulty_phase_1, faulty_phase_2, fault_bus_ret, Ia_tco, Ib_tco, Ic_tco, \
            Va_tco, Vb_tco, Vc_tco, Vaad_tco, Vbbd_tco, Vccd_tco, V_post_tco = \
            tcofa.two_phase_open_fault(n_buses, V_pre, Ybus, fault_bus_idx)
            
            return {
                'faulty_phase_1': faulty_phase_1,
                'faulty_phase_2': faulty_phase_2,
                'fault_bus': fault_bus_ret,
                'Ia': Ia_tco, 'Ib': Ib_tco, 'Ic': Ic_tco,
                'Va': Va_tco, 'Vb': Vb_tco, 'Vc': Vc_tco,
                'Vaad': Vaad_tco, 'Vbbd': Vbbd_tco, 'Vccd': Vccd_tco,
                'post_fault_voltages': V_post_tco
            }
        except Exception as e:
            print(f"Error in 2-ph OPEN fault analysis: {e}")
            raise
    
    def run_fault_analysis(self, fault_type, n_buses, fault_bus=None, fault_impedance=None):
        """
        Run the selected fault analysis type
        
        Args:
            fault_type: Type of fault (S.Fault - LLL, etc.)
            n_buses: Number of buses in the system
            fault_bus: Bus where fault occurs (optional, will be extracted from Fault component)
            fault_impedance: Fault impedance (optional)
            
        Returns:
            Dictionary with fault analysis results
        """
        try:
            # Get fault bus and impedance if not provided
            if fault_bus is None or fault_impedance is None:
                fault_bus, fault_impedance = self.get_fault_bus_and_impedance()
            
            # Map fault types to analysis functions
            fault_map = {
                "S.Fault - LLL": self.run_lll_fault,
                "S.Fault - LLLG": self.run_lllg_fault,
                "US.Fault - LG - SLG": self.run_lg_fault,
                "US.Fault - LL": self.run_ll_fault,
                "US.Fault - LLG - DLG": self.run_llg_fault,
                "US.Fault - 1-ph OPEN": self.run_1ph_open_fault,
                "US.Fault - 2-ph OPEN": self.run_2ph_open_fault
            }
            
            if fault_type not in fault_map:
                raise ValueError(f"Unknown fault type: {fault_type}")
            
            # Run analysis
            if fault_type in ["US.Fault - 1-ph OPEN", "US.Fault - 2-ph OPEN"]:
                # These don't need fault impedance
                results = fault_map[fault_type](n_buses, fault_bus)
            else:
                results = fault_map[fault_type](n_buses, fault_bus, fault_impedance)
            
            self.results = results
            return results
            
        except Exception as e:
            print(f"Error in fault analysis: {e}")
            import traceback
            traceback.print_exc()
            raise


def format_fault_results(fault_type, results):
    """
    Format fault analysis results for display
    
    Args:
        fault_type: Type of fault analysis
        results: Dictionary with fault results
        
    Returns:
        Formatted string for output
    """
    output = []
    output.append("=" * 70)
    output.append(f"FAULT ANALYSIS RESULTS: {fault_type}")
    output.append("=" * 70)
    output.append("")
    
    if "fault_bus" in results:
        output.append(f"Fault Location: Bus {results['fault_bus']}")
    
    output.append("")
    
    # Phase currents
    if "Ia" in results:
        output.append("Phase Currents (p.u.):")
        output.append(f"  Ia: {results['Ia']:.6f} ∠ {np.degrees(np.angle(results['Ia'])):.2f}°")
        output.append(f"  Ib: {results['Ib']:.6f} ∠ {np.degrees(np.angle(results['Ib'])):.2f}°")
        output.append(f"  Ic: {results['Ic']:.6f} ∠ {np.degrees(np.angle(results['Ic'])):.2f}°")
        output.append("")
    
    # Fault current (for LLL/LLLG)
    if "fault_current" in results:
        If = results['fault_current']
        output.append(f"Fault Current (p.u.): {np.abs(If):.6f} ∠ {np.degrees(np.angle(If)):.2f}°")
        output.append("")
    
    # Phase voltages
    if "Va" in results:
        output.append("Phase Voltages (p.u.):")
        output.append(f"  Va: {results['Va']:.6f} ∠ {np.degrees(np.angle(results['Va'])):.2f}°")
        output.append(f"  Vb: {results['Vb']:.6f} ∠ {np.degrees(np.angle(results['Vb'])):.2f}°")
        output.append(f"  Vc: {results['Vc']:.6f} ∠ {np.degrees(np.angle(results['Vc'])):.2f}°")
        output.append("")
    
    # Sequence components (for symmetrical faults)
    if "V0" in results:
        output.append("Voltage Sequence Components (p.u.):")
        output.append(f"  V0 (Zero-seq):     {results['V0']:.6f}")
        output.append(f"  V1 (Pos-seq):      {results['V1']:.6f}")
        output.append(f"  V2 (Neg-seq):      {results['V2']:.6f}")
        output.append("")
    
    if "I0" in results:
        output.append("Current Sequence Components (p.u.):")
        output.append(f"  I0 (Zero-seq):     {results['I0']:.6f}")
        output.append(f"  I1 (Pos-seq):      {results['I1']:.6f}")
        output.append(f"  I2 (Neg-seq):      {results['I2']:.6f}")
        output.append("")
    
    # Sequence components for unsymmetrical faults
    if "Ia1" in results and "Ia0" in results:
        output.append("Current Sequence Components at Fault Bus (p.u.):")
        output.append(f"  Ia0 (Zero-seq):    {results['Ia0']:.6f}")
        output.append(f"  Ia1 (Pos-seq):     {results['Ia1']:.6f}")
        output.append(f"  Ia2 (Neg-seq):     {results['Ia2']:.6f}")
        output.append("")
    
    if "Va1" in results and "Va0" in results:
        output.append("Voltage Sequence Components at Fault Bus (p.u.):")
        output.append(f"  Va0 (Zero-seq):    {results['Va0']:.6f}")
        output.append(f"  Va1 (Pos-seq):     {results['Va1']:.6f}")
        output.append(f"  Va2 (Neg-seq):     {results['Va2']:.6f}")
        output.append("")
    
    # Post-fault voltages at all buses
    if "post_fault_voltages" in results:
        output.append("Post-Fault Voltages at All Buses (p.u.):")
        V_post = results['post_fault_voltages']
        for i, v in enumerate(V_post):
            output.append(f"  Bus {i+1}: {np.abs(v):.6f} ∠ {np.degrees(np.angle(v)):.2f}°")
        output.append("")
    
    # Faulty phase info (for open fault)
    if "faulty_phase" in results:
        output.append(f"Faulty Phase: {results['faulty_phase']}")
        output.append("")
    
    if "faulty_phase_1" in results and "faulty_phase_2" in results:
        output.append(f"Faulty Phases: {results['faulty_phase_1']}, {results['faulty_phase_2']}")
        output.append("")
    
    output.append("=" * 70)
    
    return "\n".join(output)
