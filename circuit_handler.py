"""
Circuit handler for extracting circuit data from canvas and building Ybus matrix
"""
import numpy as np

class CircuitHandler:
    """Handles circuit data extraction and Ybus matrix construction"""
    
    def __init__(self, draggable_items, connections):
        """
        Initialize with circuit components and connections
        
        Args:
            draggable_items: Dictionary of canvas components
            connections: List of connections between components
        """
        self.draggable_items = draggable_items
        self.connections = connections
        self.components = {}
        self.buses = {}
        self.bus_map = {}
    
    def safe_float(self, value, default=0.0):
        """Safely convert value to float with default fallback"""
        try:
            if isinstance(value, str):
                value = value.strip()
                if not value:  # Empty string
                    return default
            return float(value)
        except (ValueError, TypeError):
            return default
    
    def safe_bool(self, value):
        """Safely convert value to boolean"""
        if isinstance(value, bool):
            return value
        if isinstance(value, str):
            return value.lower() in ['yes', 'true', '1', 'y']
        return bool(value)
        
    def extract_circuit_data(self):
        """Extract circuit data from canvas components"""
        bus_id = 1
        
        # Extract all components and create bus mapping
        for item, info in self.draggable_items.items():
            comp_type = info['name']
            comp_id = info['id']
            params = info.get('params', {})
            
            comp_key = f"{comp_type}_{comp_id}"
            
            if comp_type == "BusBar":
                self.buses[item] = {
                    'id': bus_id,
                    'type': 'busbar',
                    'name': f"Bus {bus_id}",
                    'voltage': self.safe_float(params.get('Voltage (kV)', 33.0), 33.0)
                }
                self.bus_map[item] = bus_id
                bus_id += 1
                
            elif comp_type == "Generator":
                # Generator is connected to a bus
                self.components[comp_key] = {
                    'type': 'generator',
                    'name': f"Gen_{comp_id}",
                    'voltage_pu': self.safe_float(params.get('Voltage Magnitude (p.u.)', 1.0), 1.0),
                    'power_pu': self.safe_float(params.get('Active Power (p.u.)', 1.0), 1.0),
                    'phase_angle': self.safe_float(params.get('Phase Angle (degrees)', 0.0), 0.0),
                    'slack': self.safe_bool(params.get('Slack Bus Generator', False)),
                    'item': item
                }
                
            elif comp_type == "Load":
                self.components[comp_key] = {
                    'type': 'load',
                    'name': f"Load_{comp_id}",
                    'active_power_pu': self.safe_float(params.get('Active Power (p.u.)', 0.5), 0.5),
                    'reactive_power_pu': self.safe_float(params.get('Reactive Power (p.u.)', 0.2), 0.2),
                    'item': item
                }
                
            elif comp_type == "Transmission-Line":
                self.components[comp_key] = {
                    'type': 'line',
                    'name': f"Line_{comp_id}",
                    'resistance': self.safe_float(params.get('Resistance R (p.u.)', 0.01), 0.01),
                    'reactance': self.safe_float(params.get('Reactance X (p.u.)', 0.05), 0.05),
                    'admittance': self.safe_float(params.get('Charging Admittance (p.u.)', 0.02), 0.02),
                    'item': item
                }
                
            elif comp_type == "Wind-Generator":
                mode = params.get('Mode Selection', 'PQ Mode')
                if isinstance(mode, str):
                    mode = mode.strip()
                
                self.components[comp_key] = {
                    'type': 'wind_gen',
                    'name': f"Wind_{comp_id}",
                    'active_power_pu': self.safe_float(params.get('Active Power (p.u.)', 0.8), 0.8),
                    'mode': mode,
                    'voltage_pu': self.safe_float(params.get('Voltage Magnitude (p.u.)', 1.0), 1.0),
                    'reactive_power_pu': self.safe_float(params.get('Reactive Power (p.u.)', 0.1), 0.1),
                    'item': item
                }
        
        return len(self.buses), self.buses, self.components, self.bus_map
    
    def build_ybus(self, n_buses):
        """
        Build Ybus matrix from circuit connections
        
        Args:
            n_buses: Number of buses in the system
            
        Returns:
            Ybus: Admittance matrix (complex)
        """
        Ybus = np.zeros((n_buses, n_buses), dtype=complex)
        
        # Create maps for quick lookup
        line_map = {}
        for comp_key, comp_info in self.components.items():
            if comp_info['type'] == 'line':
                line_map[comp_info['item']] = comp_info
        
        # Track bus-to-bus connections
        bus_connections = {}
        for i in range(n_buses):
            bus_connections[i] = []
        
        # Process each connection
        for conn in self.connections:
            start_item = conn['start']
            end_item = conn['end']
            
            # Case 1: Transmission line between two buses
            if start_item in line_map and end_item in self.bus_map:
                line_item = start_item
                bus_item = end_item
                line_info = line_map[line_item]
                bus_idx = self.bus_map[bus_item] - 1
                
                # This is bus-to-line, need to find the other bus
                # Look for another connection to this line
                for conn2 in self.connections:
                    if (conn2['start'] == line_item or conn2['end'] == line_item) and conn2 != conn:
                        other_item = conn2['end'] if conn2['start'] == line_item else conn2['start']
                        if other_item in self.bus_map:
                            other_bus_idx = self.bus_map[other_item] - 1
                            
                            # Add this bus connection
                            bus_connections[bus_idx].append({
                                'bus': other_bus_idx,
                                'R': line_info.get('resistance', 0.01),
                                'X': line_info.get('reactance', 0.05),
                                'B': line_info.get('admittance', 0.02)
                            })
                            break
            
            elif end_item in line_map and start_item in self.bus_map:
                # Reversed order
                line_item = end_item
                bus_item = start_item
                line_info = line_map[line_item]
                bus_idx = self.bus_map[bus_item] - 1
                
                # Look for another connection to this line
                for conn2 in self.connections:
                    if (conn2['start'] == line_item or conn2['end'] == line_item) and conn2 != conn:
                        other_item = conn2['end'] if conn2['start'] == line_item else conn2['start']
                        if other_item in self.bus_map:
                            other_bus_idx = self.bus_map[other_item] - 1
                            
                            # Add this bus connection
                            bus_connections[bus_idx].append({
                                'bus': other_bus_idx,
                                'R': line_info.get('resistance', 0.01),
                                'X': line_info.get('reactance', 0.05),
                                'B': line_info.get('admittance', 0.02)
                            })
                            break
            
            elif start_item in self.bus_map and end_item in self.bus_map:
                # Direct bus-to-bus connection (shouldn't happen with proper TL modeling)
                i = self.bus_map[start_item] - 1
                j = self.bus_map[end_item] - 1
                
                bus_connections[i].append({
                    'bus': j,
                    'R': 0.01,
                    'X': 0.05,
                    'B': 0.02
                })
        
        # Build Ybus from bus connections
        for i in range(n_buses):
            for connection in bus_connections[i]:
                j = connection['bus']
                R = connection['R']
                X = connection['X']
                B = connection['B']
                
                # Calculate admittance
                Z = R + 1j * X
                if abs(Z) > 1e-10:
                    Y = 1 / Z
                else:
                    Y = 1e6 + 1j * 1e6
                
                # Add to diagonal
                Ybus[i, i] += Y + 1j * B / 2
                
                # Add to off-diagonal (only once per connection)
                if i < j:
                    Ybus[i, j] -= Y
                    Ybus[j, i] -= Y
                    Ybus[j, j] += Y + 1j * B / 2
        
        # Ensure minimum diagonal values for numerical stability
        for i in range(n_buses):
            if abs(Ybus[i, i]) < 1e-4:
                # Add a small admittance to avoid singular matrix
                Ybus[i, i] += 0.01 + 1j * 0.01
        
        return Ybus
    
    def get_bus_data(self, n_buses):
        """
        Get initial bus voltage and power injection data
        
        Returns:
            V: Voltage magnitudes (p.u.)
            theta: Voltage angles (radians)
            P: Active power injections (p.u.)
            Q: Reactive power injections (p.u.)
            slack_bus: List of slack bus indices
            pv_buses: List of PV bus indices
            pq_buses: List of PQ bus indices
        """
        V = np.ones(n_buses, dtype=float)
        theta = np.zeros(n_buses, dtype=float)
        P = np.zeros(n_buses, dtype=float)
        Q = np.zeros(n_buses, dtype=float)
        
        slack_bus = []
        pv_buses = []
        pq_buses = []
        bus_has_gen = {}  # Track which buses have generators
        
        # Initialize all buses
        for item, bus_info in self.buses.items():
            bus_idx = bus_info['id'] - 1
            V[bus_idx] = 1.0
            bus_has_gen[bus_idx] = False
            
        # Process components connected to buses
        for comp_key, comp_info in self.components.items():
            if comp_info['type'] == 'generator':
                # Find connected bus
                for conn in self.connections:
                    if conn['start'] == comp_info['item'] or conn['end'] == comp_info['item']:
                        other_item = conn['end'] if conn['start'] == comp_info['item'] else conn['start']
                        if other_item in self.bus_map:
                            bus_idx = self.bus_map[other_item] - 1
                            V[bus_idx] = comp_info['voltage_pu']
                            theta[bus_idx] = np.radians(comp_info['phase_angle'])
                            P[bus_idx] = comp_info['power_pu']
                            bus_has_gen[bus_idx] = True
                            
                            if comp_info['slack']:
                                if bus_idx + 1 not in slack_bus:
                                    slack_bus.append(bus_idx + 1)
                            else:
                                if bus_idx + 1 not in pv_buses:
                                    pv_buses.append(bus_idx + 1)
                            break
                            
            elif comp_info['type'] == 'load':
                for conn in self.connections:
                    if conn['start'] == comp_info['item'] or conn['end'] == comp_info['item']:
                        other_item = conn['end'] if conn['start'] == comp_info['item'] else conn['start']
                        if other_item in self.bus_map:
                            bus_idx = self.bus_map[other_item] - 1
                            P[bus_idx] -= comp_info['active_power_pu']
                            Q[bus_idx] -= comp_info['reactive_power_pu']
                            break
                            
            elif comp_info['type'] == 'wind_gen':
                for conn in self.connections:
                    if conn['start'] == comp_info['item'] or conn['end'] == comp_info['item']:
                        other_item = conn['end'] if conn['start'] == comp_info['item'] else conn['start']
                        if other_item in self.bus_map:
                            bus_idx = self.bus_map[other_item] - 1
                            P[bus_idx] += comp_info['active_power_pu']
                            bus_has_gen[bus_idx] = True
                            
                            if comp_info['mode'] == 'PV Mode':
                                V[bus_idx] = comp_info['voltage_pu']
                                if bus_idx + 1 not in pv_buses:
                                    pv_buses.append(bus_idx + 1)
                            else:
                                Q[bus_idx] += comp_info['reactive_power_pu']
                                if bus_idx + 1 not in pq_buses:
                                    pq_buses.append(bus_idx + 1)
                            break
        
        # Ensure we have at least one slack bus
        if not slack_bus and n_buses > 0:
            slack_bus = [1]
            # Ensure slack bus is not in pv_buses
            if 1 in pv_buses:
                pv_buses.remove(1)
        
        # Assign remaining buses to PQ if not already assigned
        assigned_buses = set(slack_bus + pv_buses + pq_buses)
        for bus_id in range(1, n_buses + 1):
            if bus_id not in assigned_buses:
                pq_buses.append(bus_id)
        
        # Final validation: ensure no overlaps
        pv_buses = [b for b in pv_buses if b not in slack_bus]
        pq_buses = [b for b in pq_buses if b not in slack_bus and b not in pv_buses]
        
        return V, theta, P, Q, slack_bus, pv_buses, pq_buses
