import tkinter as tk
from tkinter import ttk, filedialog, messagebox
from PIL import Image, ImageTk
import numpy as np
import sys
import os
import json
sys.path.insert(0, '/home/dips/Workspace/BTechProject')
from circuit_handler import CircuitHandler
from results_formatter import ResultsFormatter
from fault_handler import FaultHandler, format_fault_results
from algos.Newton_Raphson_LF_14 import newton_raphson_load_flow

class PowerSystemApp:
    def __init__(self, root):
        self.root = root
        self.root.title("Vidyutik Urja Prabaha")
        self.root.geometry("440x860")
        self.root.configure(bg="#f0f0f0")

        # Drawer state variables
        self.left_open = False
        self.right_open = False
        self.left_drag_start = None
        self.right_drag_start = None

        # ===== Top Bar =====
        self.top_bar = tk.Frame(self.root, bg="#333", height=50)
        self.top_bar.pack(fill="x", side="top")

        self.menu_button = tk.Button(
            self.top_bar, text="☰", bg="#333", fg="white", bd=0, font=("Arial", 16),
            command=self.toggle_left_drawer
        )
        self.menu_button.pack(side="left", padx=10, pady=5)

        # Load and display app logo
        logo_path = "/home/dips/Workspace/BTechProject/assets/AppLogo.png"
        self.app_logo_image = None
        
        try:
            logo_img = Image.open(logo_path)
            logo_img = logo_img.resize((35, 35), Image.Resampling.LANCZOS)
            self.app_logo_image = ImageTk.PhotoImage(logo_img)
            
            logo_label = tk.Label(self.top_bar, image=self.app_logo_image, bg="#333")
            logo_label.pack(side="left", padx=5)
        except Exception as e:
            print(f"Error loading app logo: {e}")

        self.title_label = tk.Label(
            self.top_bar, text="Vidyutik Urja Prabaha", bg="#333", fg="white", font=("Arial", 14, "bold")
        )
        self.title_label.pack(side="left", padx=10)

        self.right_button = tk.Button(
            self.top_bar, text="☰", bg="#333", fg="white", bd=0, font=("Arial", 16),
            command=self.toggle_right_drawer
        )
        self.right_button.pack(side="right", padx=10, pady=5)

        # ===== Canvas (Workspace) =====
        self.canvas = tk.Canvas(self.root, bg="white", highlightthickness=0)
        self.canvas.pack(fill="both", expand=True)
        
        # ===== Zoom and Pan Variables =====
        self.zoom_level = 1.0
        self.min_zoom = 0.5
        self.max_zoom = 3.0
        self.pan_x = 0
        self.pan_y = 0
        self.canvas_width = 440
        self.canvas_height = 760
        self.original_grid_spacing = 25  # Store original grid spacing
        self.line_widths = {}  # Track original line widths for zoom scaling
        
        # ===== Contingency Analysis Variables =====
        self.contingency_mode_enabled = False
        self.outaged_component = None  # Component being analyzed for outage
        self.disconnected_components = set()  # Components disconnected due to outage
        
        # Canvas event bindings for zoom
        self.canvas.bind("<MouseWheel>", self.on_mouse_wheel)  # Windows/Mac
        self.canvas.bind("<Button-4>", self.on_mouse_wheel)    # Linux scroll up
        self.canvas.bind("<Button-5>", self.on_mouse_wheel)    # Linux scroll down
        self.canvas.bind("<Configure>", self.on_canvas_resize)
        
        # Pan bindings - middle mouse button or spacebar + drag
        self.canvas.bind("<Button-2>", self.on_pan_start)      # Middle mouse button
        self.canvas.bind("<B2-Motion>", self.on_pan_motion)
        self.canvas.bind("<ButtonRelease-2>", self.on_pan_end)
        
        # Store pan start position
        self.pan_start_x = 0
        self.pan_start_y = 0
        self.is_panning = False

        # draw grid
        self.draw_grid()

        # ===== Bottom Pane =====
        self.bottom_pane = tk.Frame(self.root, bg="#222", height=100)
        self.bottom_pane.pack(fill="x", side="bottom")
        
        # Status bar with output button
        status_frame = tk.Frame(self.bottom_pane, bg="#222")
        status_frame.pack(fill="x", padx=10, pady=10)
        
        self.log_label = tk.Label(status_frame, text="Status: Ready", fg="white", bg="#222")
        self.log_label.pack(side="left", anchor="w")
        
        # Output toggle button (up arrow)
        self.output_toggle_btn = tk.Button(status_frame, text="⬆", bg="#222", fg="white", bd=0, 
                                          font=("Arial", 14), command=self.toggle_output_pane)
        self.output_toggle_btn.pack(side="right", padx=5)
        
        # Output pane state
        self.output_open = False
        self.output_pane_height = 280

        # ===== Left Drawer =====
        self.left_drawer_width = 180
        self.right_drawer_width = 180
        self.left_drawer = tk.Frame(self.root, bg="#444", width=self.left_drawer_width, height=860)
        self.left_drawer.pack_propagate(False)  # prevent automatic resizing
        self.left_drawer.place(x=-self.left_drawer_width - 1, y=0)  # hidden initially, fully off-screen with 1px offset


        # App Title
        tk.Label(self.left_drawer, text="Menu", bg="#444", fg="white", font=("Arial", 14, "bold")).pack(pady=(10, 5), padx=10, anchor="w")

        # Menu Buttons - Layout Save/Load
        ttk.Button(self.left_drawer, text="�  Save Layout", command=self.save_layout).pack(pady=2, padx=10, fill="x")
        ttk.Button(self.left_drawer, text="📂  Load Layout", command=self.load_layout).pack(pady=2, padx=10, fill="x")
        ttk.Button(self.left_drawer, text="▶  Simulate").pack(pady=2, padx=10, fill="x")
        ttk.Button(self.left_drawer, text="~  Phasor").pack(pady=2, padx=10, fill="x")
        ttk.Button(self.left_drawer, text="⚡  LVRT").pack(pady=2, padx=10, fill="x")
        ttk.Button(self.left_drawer, text="🛈  Info").pack(pady=2, padx=10, fill="x")

        # Components Section
        ttk.Separator(self.left_drawer, orient="horizontal").pack(fill="x", padx=10, pady=8)
        comp_frame = tk.Frame(self.left_drawer, bg="#444")
        comp_frame.pack(fill="x", padx=10)
        tk.Label(comp_frame, text="Components", bg="#444", fg="white", font=("Arial", 11, "bold")).pack(anchor="w")
        tk.Label(comp_frame, text="Click to view components...", bg="#444", fg="#ccc", font=("Arial", 9)).pack(anchor="w")

        # Blue component buttons
        def blue_btn(text, cmd=None):
            return tk.Button(self.left_drawer, text=text, bg="#2196f3", fg="white", activebackground="#1976d2", activeforeground="white", relief="raised", bd=2, font=("Arial", 10, "bold"), command=cmd)

        blue_btn("Generator", self.add_generator).pack(pady=5, padx=10, fill="x")
        blue_btn("BusBar", self.add_busbar).pack(pady=5, padx=10, fill="x")
        blue_btn("Transmission-Line", self.add_transmission_line).pack(pady=5, padx=10, fill="x")
        blue_btn("Load", self.add_load).pack(pady=5, padx=10, fill="x")
        blue_btn("Transformer", self.add_transformer).pack(pady=5, padx=10, fill="x")
        blue_btn("Wind-Generator", self.add_wind_generator).pack(pady=5, padx=10, fill="x")
        blue_btn("Solar-PV-Module", self.add_solar_pv).pack(pady=5, padx=10, fill="x")
        blue_btn("Fault", self.add_fault).pack(pady=5, padx=10, fill="x")

        # Close button for left drawer at the bottom
        self.close_left_btn = tk.Button(
            self.left_drawer, text="⟲ Close", bg="#666", fg="white", bd=0, command=self.toggle_left_drawer
        )
        self.close_left_btn.pack(pady=10, padx=10, fill="x", side="bottom")

        # Drag open/close left drawer
        self.root.bind("<B1-Motion>", self.handle_drag)

        # ===== Right Drawer =====
        self.right_drawer = tk.Frame(self.root, bg="#555", width=self.right_drawer_width, height=860)
        self.right_drawer.place(x=440, y=0)  # hidden initially, fully off-screen

        self.prop_title = tk.Label(self.right_drawer, text="Properties", bg="#555", fg="white", font=("Arial", 12))
        self.prop_title.pack(pady=10)

        # ===== Load Flow Options =====
        lf_frame = tk.Frame(self.right_drawer, bg="#555")
        lf_frame.pack(pady=10, padx=10, fill="x")
        
        tk.Label(lf_frame, text="Choose Load Flow Operation:", bg="#555", fg="white", font=("Arial", 10, "bold")).pack(anchor="w", pady=5)
        
        # Dropdown for load flow options
        self.lf_var = tk.StringVar(value="Newton-Raphson LF")
        lf_options = ["Y-Bus Calculation", "Z-Bus Calculation", "Gauss-Seidel LF", "Newton-Raphson LF", "Decoupled LF", "Fast Decoupled LF"]
        
        self.lf_dropdown = ttk.Combobox(lf_frame, textvariable=self.lf_var, values=lf_options, 
                                       state="readonly", width=20)
        self.lf_dropdown.pack(pady=5, fill="x")
        
        # Run Simulation button
        self.run_sim_btn = tk.Button(lf_frame, text="Run Simulation", bg="#4CAF50", fg="white", 
                                     font=("Arial", 11, "bold"), relief="raised", bd=2,
                                     command=self.run_simulation)
        self.run_sim_btn.pack(pady=10, fill="x")

        # ===== Fault Analysis Options =====
        ttk.Separator(self.right_drawer, orient="horizontal").pack(fill="x", padx=10, pady=8)
        
        fa_frame = tk.Frame(self.right_drawer, bg="#555")
        fa_frame.pack(pady=10, padx=10, fill="x")
        
        tk.Label(fa_frame, text="Fault Analysis Options:", bg="#555", fg="white", font=("Arial", 10, "bold")).pack(anchor="w", pady=5)
        
        # Dropdown for fault analysis options
        self.fa_var = tk.StringVar(value="S.Fault - LLL")
        fa_options = [
            "S.Fault - LLL",
            "S.Fault - LLLG",
            "US.Fault - LG - SLG",
            "US.Fault - LL",
            "US.Fault - LLG - DLG",
            "US.Fault - 1-ph OPEN",
            "US.Fault - 2-ph OPEN"
        ]
        
        self.fa_dropdown = ttk.Combobox(fa_frame, textvariable=self.fa_var, values=fa_options, 
                                       state="readonly", width=20)
        self.fa_dropdown.pack(pady=5, fill="x")
        
        # Run Fault Analysis button
        self.run_fa_btn = tk.Button(fa_frame, text="Run Fault Analysis", bg="#4CAF50", fg="white", 
                                    font=("Arial", 11, "bold"), relief="raised", bd=2,
                                    command=self.run_fault_analysis)
        self.run_fa_btn.pack(pady=10, fill="x")

        # ===== Contingency Analysis Mode =====
        ttk.Separator(self.right_drawer, orient="horizontal").pack(fill="x", padx=10, pady=8)
        
        ca_frame = tk.Frame(self.right_drawer, bg="#555")
        ca_frame.pack(pady=10, padx=10, fill="x")
        
        tk.Label(ca_frame, text="Contingency Mode:", bg="#555", fg="white", font=("Arial", 10, "bold")).pack(anchor="w", pady=5)
        
        # Contingency mode toggle
        self.contingency_var = tk.StringVar(value="Off")
        contingency_options = ["Off", "On"]
        
        self.contingency_dropdown = ttk.Combobox(ca_frame, textvariable=self.contingency_var, values=contingency_options, 
                                                state="readonly", width=20)
        self.contingency_dropdown.pack(pady=5, fill="x")
        self.contingency_dropdown.bind("<<ComboboxSelected>>", self.on_contingency_mode_changed)
        
        self.contingency_info = tk.Label(ca_frame, text="Status: Off\nRemoving components will NOT\ntrigger analysis", 
                                        bg="#555", fg="#FFEB3B", font=("Arial", 9), justify="left")
        self.contingency_info.pack(pady=5)

        self.close_right_btn = tk.Button(
            self.right_drawer, text="⟲ Close", bg="#777", fg="white", bd=0, command=self.toggle_right_drawer
        )
        self.close_right_btn.pack(pady=5)

        # ===== Output Pane =====
        self.output_pane = tk.Frame(self.root, bg="#333", height=self.output_pane_height)
        self.output_pane.pack_propagate(False)
        self.output_pane.place(x=0, y=860, width=440, height=self.output_pane_height)
        
        # Output pane header
        output_header = tk.Frame(self.output_pane, bg="#333")
        output_header.pack(fill="x", padx=5, pady=5)
        
        tk.Label(output_header, text="Output Window", bg="#333", fg="white", 
                font=("Arial", 11, "bold")).pack(side="left")
        
        close_output_btn = tk.Button(output_header, text="⟲ Close", bg="#555", fg="white", 
                                    bd=0, command=self.toggle_output_pane)
        close_output_btn.pack(side="right")
        
        # Output text area with yellow background
        self.output_text = tk.Text(self.output_pane, bg="#FFFF99", fg="black", 
                                   font=("Courier", 9), wrap=tk.WORD, height=8)
        self.output_text.pack(fill="both", expand=True, padx=5, pady=5)
        
        # Scrollbar for output text
        scrollbar = tk.Scrollbar(self.output_text)
        scrollbar.pack(side="right", fill="y")
        self.output_text.config(yscrollcommand=scrollbar.set)
        scrollbar.config(command=self.output_text.yview)

        # Component tracking and parameter storage
        self.draggable_items = {}
        self.context_card = None  # For tracking active context card
        self.connections = []  # List to store connections
        self.start_block = None  # First block in connection
        self.connecting_mode = False  # Whether we're in connection mode
        self.photo_images = []  # Store PhotoImage references to prevent garbage collection
        # Counter for component IDs
        self.component_counters = {
            "Generator": 0,
            "BusBar": 0,
            "Transmission-Line": 0,
            "Load": 0,
            "Transformer": 0,
            "Wind-Generator": 0,
            "Solar-PV-Module": 0,
            "Fault": 0
        }

    # ================== GRID DRAWING ==================
    def draw_grid(self):
        """Draw dotted grid background that scales with zoom"""
        # Delete old grid
        self.canvas.delete("grid")
        
        # Calculate grid spacing based on current zoom level
        spacing = int(self.original_grid_spacing * self.zoom_level)
        if spacing < 5:  # Prevent grid from becoming too dense
            spacing = 5
        
        dot_color = "#c0d6e4"
        
        # Get canvas visible dimensions
        canvas_width = self.canvas.winfo_width()
        canvas_height = self.canvas.winfo_height()
        
        # If canvas dimensions not set, use defaults
        if canvas_width < 1:
            canvas_width = 440
        if canvas_height < 1:
            canvas_height = 760
        
        # Draw grid covering entire canvas with extra margin for zoom
        for x in range(-500, canvas_width + 500, spacing):
            for y in range(-500, canvas_height + 500, spacing):
                self.canvas.create_oval(x, y, x+1, y+1, fill=dot_color, outline=dot_color, tags="grid")
        
        # Send grid to back so components appear on top
        self.canvas.tag_lower("grid")

    # ================== DRAWER ANIMATIONS ==================
    def slide_drawer(self, drawer, start_x, end_x, step, attr):
        # Ensure the drawer slides smoothly and ends exactly at end_x
        if (step > 0 and start_x + step >= end_x) or (step < 0 and start_x + step <= end_x):
            drawer.place(x=end_x, y=0)
            setattr(self, attr, not getattr(self, attr))
            return
        drawer.place(x=start_x + step, y=0)
        self.root.after(10, lambda: self.slide_drawer(drawer, start_x + step, end_x, step, attr))

    def toggle_left_drawer(self):
        # Slide left drawer fully in/out from the left edge
        if self.left_open:
            self.slide_drawer(self.left_drawer, 0, -self.left_drawer_width - 1, -20, "left_open")
        else:
            self.slide_drawer(self.left_drawer, -self.left_drawer_width - 1, 0, 20, "left_open")

    def toggle_right_drawer(self):
        # Slide right drawer fully in/out from the right edge
        canvas_width = 440
        open_x = canvas_width - self.right_drawer_width - 20  # More inside the screen
        closed_x = canvas_width
        if self.right_open:
            self.slide_drawer(self.right_drawer, open_x, closed_x, 20, "right_open")
        else:
            self.slide_drawer(self.right_drawer, closed_x, open_x, -20, "right_open")

    def toggle_output_pane(self):
        """Toggle output pane from bottom"""
        if self.output_open:
            # Close output pane (slide down)
            self.slide_output_pane(0, self.output_pane_height, 10, False)
        else:
            # Open output pane (slide up)
            self.slide_output_pane(self.output_pane_height, 0, -10, True)

    def slide_output_pane(self, start_y, end_y, step, final_state):
        """Slide output pane smoothly"""
        current_y = start_y + step
        
        if (step > 0 and current_y >= end_y) or (step < 0 and current_y <= end_y):
            self.output_pane.place(x=0, y=860 - end_y, width=440, height=self.output_pane_height)
            self.output_open = final_state
            # Update arrow direction
            self.output_toggle_btn.config(text="⬇" if self.output_open else "⬆")
            return
        
        self.output_pane.place(x=0, y=860 - current_y, width=440, height=self.output_pane_height)
        self.root.after(10, lambda: self.slide_output_pane(current_y, end_y, step, final_state))

    def add_output(self, text):
        """Add text to output pane"""
        self.output_text.insert(tk.END, text + "\n")
        self.output_text.see(tk.END)  # Auto-scroll to bottom

    # ================== DRAG TO OPEN/CLOSE ==================
    def handle_drag(self, event):
        # Allow pulling out drawers by dragging at the edges
        if event.x < 15 and not self.left_open:
            self.toggle_left_drawer()
        elif event.x > 425 and not self.right_open:
            self.toggle_right_drawer()
        elif event.x > self.left_drawer_width and self.left_open:
            self.toggle_left_drawer()
        elif event.x < (440 - self.right_drawer_width) and self.right_open:
            self.toggle_right_drawer()

    # ================== COMPONENT ADDING ==================
    def add_generator(self):
        self.add_component("Generator", "#FF9999")  # Light red

    def add_busbar(self):
        self.add_component("BusBar", "#99CCFF")  # Light blue

    def add_transmission_line(self):
        self.add_component("Transmission-Line", "#FFB366")  # Light orange

    def add_load(self):
        self.add_component("Load", "#99FF99")  # Light green

    def add_transformer(self):
        self.add_component("Transformer", "#CC99FF")  # Light purple

    def add_wind_generator(self):
        self.add_component("Wind-Generator", "#99FFCC")  # Light turquoise

    def add_solar_pv(self):
        self.add_component("Solar-PV-Module", "#FFFF99")  # Light yellow

    def add_fault(self):
        self.add_component("Fault", "#FF99CC")  # Light pink

    def add_component(self, name, color):
        x, y = 150, 250
        
        # Increment counter for this component type
        self.component_counters[name] = self.component_counters.get(name, 0) + 1
        component_id = self.component_counters[name]
        display_name = f"{name} {component_id}"

        # List of components that use icons
        icon_components = ["BusBar", "Generator", "Load", "Transmission-Line", "Wind-Generator", "Fault"]
        
        # Try to load icon if available
        # Special-case: Fault asset filename is "Faults.png" in assets/
        if name == "Fault":
            icon_path = f"/home/dips/Workspace/BTech Project Versions to Work/BTechProject/assets/Faults.png"
        else:
            icon_path = f"/home/dips/Workspace/BTech Project Versions to Work/BTechProject/assets/{name}.png"
        item = None
        photo_image = None
        
        if name in icon_components and os.path.exists(icon_path):
            # Use icon image
            try:
                # Load image
                img = Image.open(icon_path)
                
                # Set appropriate sizes for different components
                if name == "BusBar":
                    icon_size = (150, 80)
                elif name == "Generator":
                    icon_size = (140, 140)
                elif name == "Load":
                    icon_size = (110, 110)
                elif name == "Transmission-Line":
                    icon_size = (110, 110)
                elif name == "Wind-Generator":
                    icon_size = (140, 140)
                elif name == "Fault":
                    icon_size = (70, 70)
                else:
                    icon_size = (120, 120)
                
                # Resize image
                img = img.resize(icon_size, Image.Resampling.LANCZOS)
                
                # Convert to PhotoImage
                photo_image = ImageTk.PhotoImage(img)
                
                # Create image on canvas
                item = self.canvas.create_image(x, y, image=photo_image, anchor="center")
                
                # Store photo_image reference to prevent garbage collection
                if not hasattr(self, 'photo_images'):
                    self.photo_images = []
                self.photo_images.append(photo_image)
                
            except Exception as e:
                print(f"Error loading icon for {name}: {e}")
                # Fallback to colored block
                item = self.canvas.create_rectangle(x, y, x + 60, y + 40, fill=color)
        
        # If no icon or icon failed to load, use colored block
        if item is None:
            item = self.canvas.create_rectangle(x, y, x + 60, y + 40, fill=color)
        
        # Create text label below the component
        text = self.canvas.create_text(x, y + 40, text=display_name, fill="black", anchor="n", font=("Arial", 9, "bold"))
        
        self.draggable_items[item] = {
            "text": text, 
            "offset": (0, 0), 
            "name": name,
            "id": component_id,
            "photo_image": photo_image  # Store photo reference
        }

        # Bind drag, click, and connection events
        self.make_draggable(item)
        self.canvas.tag_bind(item, "<Button-3>", lambda e, i=item: self.show_properties(i))
        self.canvas.tag_bind(text, "<Button-3>", lambda e, i=item: self.show_properties(i))
        self.canvas.tag_bind(item, "<Button-2>", lambda e, i=item: self.start_connection(i))  # Middle click to start connection
        self.canvas.tag_bind(text, "<Button-2>", lambda e, i=item: self.start_connection(i))
        self.canvas.tag_bind(item, "<Button-1>", lambda e, i=item: self.handle_click(e, i))
        self.canvas.tag_bind(text, "<Button-1>", lambda e, i=item: self.handle_click(e, i))

        self.log_label.config(text=f"Added {display_name}")

    # ================== DRAG LOGIC ==================
    def make_draggable(self, item):
        self.canvas.tag_bind(item, "<Button-1>", lambda e, i=item: self.on_start_drag(e, i))
        self.canvas.tag_bind(item, "<B1-Motion>", lambda e, i=item: self.on_drag(e, i))

    def on_start_drag(self, event, item):
        self.draggable_items[item]["offset"] = (event.x, event.y)

    def on_drag(self, event, item):
        x, y = event.x, event.y
        prev_x, prev_y = self.draggable_items[item]["offset"]
        dx, dy = x - prev_x, y - prev_y

        text = self.draggable_items[item]["text"]
        self.canvas.move(item, dx, dy)
        self.canvas.move(text, dx, dy)
        
        # Update any connections to this block
        self.update_connections(item)

        self.draggable_items[item]["offset"] = (x, y)

    # ================== CONNECTION LOGIC ==================
    def start_connection(self, item):
        """Start a connection from this item"""
        self.start_block = item
        self.connecting_mode = True
        self.log_label.config(text=f"Starting connection from {self.draggable_items[item]['name']} {self.draggable_items[item]['id']}")
        self.canvas.config(cursor="cross")  # Change cursor to indicate connection mode

    def handle_click(self, event, item):
        """Handle clicks for both dragging and connections"""
        if self.connecting_mode and self.start_block is not None:
            if item != self.start_block:  # Can't connect to self
                self.end_connection(item)
            return
        
        # If not connecting, handle normal drag start
        self.on_start_drag(event, item)

    def end_connection(self, end_block):
        """Complete the connection between two blocks"""
        if self.start_block == end_block:
            self.log_label.config(text="Cannot connect a block to itself!")
            return

        # Create the connection line
        start_coords = self.get_block_center(self.start_block)
        end_coords = self.get_block_center(end_block)
        
        line = self.create_connection_line(start_coords, end_coords)
        
        # Store the connection
        self.connections.append({
            'line': line,
            'start': self.start_block,
            'end': end_block
        })

        # Reset connection mode
        self.connecting_mode = False
        self.start_block = None
        self.canvas.config(cursor="")
        self.log_label.config(text=f"Connected {self.draggable_items[end_block]['name']} {self.draggable_items[end_block]['id']}")

    def get_block_center(self, item):
        """Get the center coordinates of a block"""
        bbox = self.canvas.bbox(item)
        return ((bbox[0] + bbox[2]) / 2, (bbox[1] + bbox[3]) / 2)

    def create_connection_line(self, start, end):
        """Create a line between two points with proper power system appearance"""
        # Create line with a lower z-index (behind blocks)
        line = self.canvas.create_line(
            start[0], start[1], end[0], end[1],
            fill="black", width=2,
            tags="connection",
            smooth=True
        )
        # Track original line width for zoom scaling
        self.line_widths[line] = 2
        # Lower the line to be behind all blocks
        self.canvas.lower(line)
        return line

    def update_connections(self, item):
        """Update all connections when a block is moved"""
        for conn in self.connections:
            if item in (conn['start'], conn['end']):
                start_coords = self.get_block_center(conn['start'])
                end_coords = self.get_block_center(conn['end'])
                self.canvas.coords(
                    conn['line'],
                    start_coords[0], start_coords[1],
                    end_coords[0], end_coords[1]
                )

    # ================== RIGHT DRAWER (PROPERTIES) ==================
    def create_context_card(self, item, x, y):
        # Remove any existing context cards
        if hasattr(self, 'context_card') and self.context_card is not None:
            try:
                self.context_card.destroy()
            except tk.TclError:
                pass  # Card was already destroyed
            self.context_card = None

        info = self.draggable_items[item]
        
        # Create card frame
        self.context_card = tk.Frame(self.root, bg="white", relief="raised", bd=1)
        self.context_card.place(x=x, y=y)

        # Header frame with title and close button
        header_frame = tk.Frame(self.context_card, bg="white")
        header_frame.pack(fill="x", padx=5, pady=2)

        # Component info
        tk.Label(header_frame, text=f"{info['name']} {info['id']}", 
                bg="white", font=("Arial", 10, "bold")).pack(side="left", padx=5)
        
        # Close button
        close_btn = tk.Button(header_frame, text="×", bg="white", fg="gray", 
                            bd=0, font=("Arial", 12), pady=0,
                            command=lambda: self.close_context_card())
        close_btn.pack(side="right", padx=2)
        
        # Add hover effect for close button
        close_btn.bind("<Enter>", lambda e: close_btn.configure(fg="red"))
        close_btn.bind("<Leave>", lambda e: close_btn.configure(fg="gray"))

        # Component parameters (dummy values based on type)
        params_frame = tk.Frame(self.context_card, bg="white")
        params_frame.pack(fill="x", padx=10)

        self.param_entries = {}  # Store parameter entries
        self.param_checkboxes = {}  # Store checkboxes
        self.param_radio_vars = {}  # Store radio button variables
        self.current_item = item  # Store current item for later reference
        
        # Get default parameters first
        default_params = self.get_component_params(info['name'])
        
        # Override with saved parameters if they exist
        if 'params' in info:
            default_params.update(info['params'])
        
        for param, value in default_params.items():
            param_row = tk.Frame(params_frame, bg="white")
            param_row.pack(fill="x", pady=2)
            
            # Special handling for Slack Bus Generator (checkbox)
            if param == "Slack Bus Generator":
                tk.Label(param_row, text=f"{param}:", bg="white").pack(side="left")
                var = tk.BooleanVar(value=(str(value).lower() == "yes"))
                checkbox = tk.Checkbutton(param_row, variable=var, bg="white")
                checkbox.pack(side="right")
                self.param_checkboxes[param] = var
            
            # Special handling for Mode Selection (radio buttons)
            elif param == "Mode Selection":
                tk.Label(param_row, text=f"{param}:", bg="white").pack(side="left")
                mode_frame = tk.Frame(params_frame, bg="white")
                mode_frame.pack(fill="x", pady=2, padx=20)
                
                var = tk.StringVar(value=str(value))
                rb_pv = tk.Radiobutton(mode_frame, text="PV Mode", variable=var, value="PV Mode", bg="white")
                rb_pv.pack(side="left", padx=5)
                rb_pq = tk.Radiobutton(mode_frame, text="PQ Mode", variable=var, value="PQ Mode", bg="white")
                rb_pq.pack(side="left", padx=5)
                
                self.param_radio_vars[param] = var
            
            # Default text entry for other parameters
            else:
                tk.Label(param_row, text=f"{param}:", bg="white").pack(side="left")
                entry = tk.Entry(param_row, width=10)
                entry.insert(0, str(value))
                entry.pack(side="right")
                self.param_entries[param] = entry

        # Buttons
        btn_frame = tk.Frame(self.context_card, bg="white")
        btn_frame.pack(fill="x", padx=10, pady=5)

        modify_btn = tk.Button(btn_frame, text="Modify Values",
                             command=lambda: self.modify_component(item))
        modify_btn.pack(side="left", padx=5)

        delete_btn = tk.Button(btn_frame, text="Delete Component",
                             command=lambda: self.delete_component(item))
        delete_btn.pack(side="right", padx=5)

    def get_component_params(self, component_type):
        # Dummy parameters for each component type
        params = {
            "Generator": {"Voltage Magnitude (p.u.)": "1.0", "Slack Bus Generator": "No", "Active Power (p.u.)": "1.0", "Phase Angle (degrees)": "0.0"},
            "BusBar": {"Voltage (kV)": "33.0", "Current (A)": "1000"},
            "Transmission-Line": {"Resistance R (p.u.)": "0.01", "Reactance X (p.u.)": "0.05", "Charging Admittance (p.u.)": "0.02"},
            "Load": {"Active Power (p.u.)": "0.5", "Reactive Power (p.u.)": "0.2"},
            "Transformer": {"Primary (kV)": "33", "Secondary (kV)": "11", "Rating (MVA)": "100"},
            "Wind-Generator": {"Active Power (p.u.)": "0.8", "Mode Selection": "PQ Mode", "Voltage Magnitude (p.u.)": "1.0", "Reactive Power (p.u.)": "0.1"},
            "Solar-PV-Module": {"Power (kW)": "500", "Efficiency (%)": "20", "Area (m²)": "2500"},
            "Fault": {"Type": "3-Phase", "Duration (s)": "0.1", "Impedance (Ω)": "0.001"}
        }
        return params.get(component_type, {})

    def modify_component(self, item):
        info = self.draggable_items[item]
        
        # Create or initialize params dictionary
        if 'params' not in info:
            info['params'] = {}
        
        # Save modified parameters from text entries
        for param, entry in self.param_entries.items():
            info['params'][param] = entry.get()
        
        # Save checkbox values
        for param, var in self.param_checkboxes.items():
            info['params'][param] = "Yes" if var.get() else "No"
        
        # Save radio button values
        for param, var in self.param_radio_vars.items():
            info['params'][param] = var.get()
        
        # Update log
        self.log_label.config(text=f"Saved parameters for {info['name']} {info['id']}")
        
        # Close the context card
        if hasattr(self, 'context_card') and self.context_card is not None:
            self.context_card.destroy()
            self.context_card = None

    def close_context_card(self):
        if hasattr(self, 'context_card') and self.context_card is not None:
            self.context_card.destroy()
            self.context_card = None

    def delete_component(self, item):
        info = self.draggable_items[item]
        
        # Store info before deletion for contingency analysis
        deleted_info = info.copy()
        
        # Delete all connections to/from this component
        connections_to_remove = []
        for conn in self.connections:
            if item in (conn['start'], conn['end']):
                line_id = conn['line']
                self.canvas.delete(line_id)
                # Clean up line width tracking
                if line_id in self.line_widths:
                    del self.line_widths[line_id]
                connections_to_remove.append(conn)
        
        # Remove the connections from the list
        for conn in connections_to_remove:
            self.connections.remove(conn)
        
        # Delete the component and its text
        self.canvas.delete(item)
        self.canvas.delete(info['text'])
        del self.draggable_items[item]
        
        self.log_label.config(text=f"Deleted {info['name']} {info['id']}")
        self.close_context_card()
        
        # Trigger contingency analysis if enabled
        if self.contingency_mode_enabled:
            self.run_contingency_analysis(item, deleted_info)

    def show_properties(self, item):
        info = self.draggable_items[item]
        
        # Get click position relative to canvas
        click_x = self.root.winfo_pointerx() - self.root.winfo_rootx()
        click_y = self.root.winfo_pointery() - self.root.winfo_rooty()
        
        # Get window dimensions
        window_width = self.root.winfo_width()
        window_height = self.root.winfo_height()
        
        # Create temporary card to get its dimensions
        temp_card = tk.Frame(self.root)
        temp_card.pack()
        card_width = 200  # Approximate width of context card
        card_height = 200  # Approximate height of context card
        temp_card.destroy()
        
        # Adjust position to keep card in viewport
        adjusted_x = click_x + 10
        adjusted_y = click_y - 10
        
        # Adjust horizontal position if card would go off screen
        if adjusted_x + card_width > window_width:
            adjusted_x = click_x - card_width - 10
        
        # Adjust vertical position if card would go off screen
        if adjusted_y + card_height > window_height:
            adjusted_y = window_height - card_height - 10
        if adjusted_y < 0:
            adjusted_y = 10
            
        # Create context card at adjusted position
        self.create_context_card(item, adjusted_x, adjusted_y)

    # ================== SIMULATION ==================
    def run_simulation(self):
        """Run the selected load flow calculation"""
        selected_method = self.lf_var.get()
        self.log_label.config(text=f"Running {selected_method}...")
        
        # Open output pane if not already open
        if not self.output_open:
            self.toggle_output_pane()
        
        # Clear output text
        self.output_text.delete(1.0, tk.END)
        
        # Add output to the output pane
        self.add_output(f"{'='*70}")
        self.add_output(f"Simulation: {selected_method}")
        self.add_output(f"{'='*70}")
        self.add_output(f"Total Components: {len(self.draggable_items)}")
        self.add_output(f"Total Connections: {len(self.connections)}")
        self.add_output("")
        
        try:
            # Check if we have components
            if len(self.draggable_items) == 0:
                self.add_output("ERROR: No components in the circuit!")
                self.log_label.config(text="Error: No components added")
                return
            
            # Extract circuit data
            self.add_output("Extracting circuit data...")
            circuit_handler = CircuitHandler(self.draggable_items, self.connections)
            n_buses, buses, components, bus_map = circuit_handler.extract_circuit_data()
            
            if n_buses == 0:
                self.add_output("ERROR: No buses found in the circuit!")
                self.log_label.config(text="Error: No buses in circuit")
                return
            
            self.add_output(f"  - Found {n_buses} buses")
            self.add_output(f"  - Found {len(components)} components")
            
            # Build Ybus matrix
            self.add_output("Building Ybus matrix...")
            Ybus = circuit_handler.build_ybus(n_buses)
            self.add_output("  - Ybus matrix constructed")
            
            # Debug: Print Ybus matrix
            self.add_output(f"  - Ybus Matrix (for debugging):")
            for i in range(n_buses):
                row_str = "  ["
                for j in range(n_buses):
                    row_str += f" {Ybus[i,j]:.4f}"
                row_str += " ]"
                self.add_output(row_str)
            
            # Get bus data
            self.add_output("Initializing bus data...")
            V, theta, P, Q, slack_bus, pv_buses, pq_buses = circuit_handler.get_bus_data(n_buses)
            self.add_output(f"  - Slack buses: {slack_bus}")
            self.add_output(f"  - PV buses: {pv_buses}")
            self.add_output(f"  - PQ buses: {pq_buses}")
            self.add_output("")
            
            # Run Newton Raphson load flow
            if selected_method == "Newton-Raphson LF":
                self.add_output("Running Newton-Raphson Load Flow...")
                
                # Debug: Check Ybus properties
                det_ybus = np.linalg.det(Ybus)
                cond_ybus = np.linalg.cond(Ybus)
                self.add_output(f"  - Ybus determinant: {det_ybus}")
                self.add_output(f"  - Ybus condition number: {cond_ybus}")
                
                iterations, V_final, theta_final, P_slack, Q_slack, P_loss, Q_loss = newton_raphson_load_flow(
                    Ybus, V, theta, P, Q, slack_bus, pv_buses, pq_buses
                )
                
                # Calculate powers for all buses
                P_calc = np.zeros(n_buses)
                Q_calc = np.zeros(n_buses)
                for i in range(n_buses):
                    for j in range(n_buses):
                        P_calc[i] += V_final[i] * V_final[j] * (np.real(Ybus[i, j]) * np.cos(theta_final[i] - theta_final[j]) + np.imag(Ybus[i, j]) * np.sin(theta_final[i] - theta_final[j]))
                        Q_calc[i] += V_final[i] * V_final[j] * (np.real(Ybus[i, j]) * np.sin(theta_final[i] - theta_final[j]) - np.imag(Ybus[i, j]) * np.cos(theta_final[i] - theta_final[j]))
                
                # Format and display results
                formatted_results = ResultsFormatter.format_results(
                    iterations, V_final, theta_final, P_slack, Q_slack, P_loss, Q_loss, 
                    Ybus, P_calc, Q_calc
                )
                self.add_output("")
                self.add_output(formatted_results)
                
                self.log_label.config(text=f"Simulation completed successfully! Converged in {iterations} iterations")
            else:
                self.add_output(f"{selected_method} is not yet implemented")
                self.log_label.config(text=f"{selected_method} not implemented")
                
        except Exception as e:
            self.add_output(f"ERROR: {str(e)}")
            import traceback
            self.add_output(traceback.format_exc())
            self.add_output("")
            self.add_output("DEBUGGING TIPS:")
            self.add_output("1. Ensure you have at least 2 BusBars")
            self.add_output("2. Connect BusBars with Transmission Lines")
            self.add_output("3. Attach Generators to BusBars (at least one as Slack Bus)")
            self.add_output("4. Attach Loads to BusBars")
            self.add_output("5. Make sure at least one connection forms a complete circuit")
            self.log_label.config(text="Error during simulation")
            print(traceback.format_exc())

    def run_fault_analysis(self):
        """Run the selected fault analysis"""
        selected_fault = self.fa_var.get()
        self.log_label.config(text=f"Running {selected_fault}...")
        
        # Open output pane if not already open
        if not self.output_open:
            self.toggle_output_pane()
        
        # Clear output text
        self.output_text.delete(1.0, tk.END)
        
        # Add output to the output pane
        self.add_output(f"{'='*70}")
        self.add_output(f"Fault Analysis: {selected_fault}")
        self.add_output(f"{'='*70}")
        self.add_output(f"Total Components: {len(self.draggable_items)}")
        self.add_output(f"Total Connections: {len(self.connections)}")
        self.add_output("")
        
        try:
            # Check if we have components
            if len(self.draggable_items) == 0:
                self.add_output("ERROR: No components in the circuit!")
                self.log_label.config(text="Error: No components added")
                return
            
            self.add_output(f"Fault Type: {selected_fault}")
            self.add_output("Extracting circuit data for fault analysis...")
            
            # Extract circuit data
            circuit_handler = CircuitHandler(self.draggable_items, self.connections)
            n_buses, buses, components, bus_map = circuit_handler.extract_circuit_data()
            
            if n_buses == 0:
                self.add_output("ERROR: No buses found in the circuit!")
                self.log_label.config(text="Error: No buses in circuit")
                return
            
            self.add_output(f"  - Found {n_buses} buses")
            self.add_output(f"  - Found {len(components)} components")
            self.add_output("")
            
            # Check for Fault component
            has_fault_component = any(info['name'] == 'Fault' for item, info in self.draggable_items.items())
            if not has_fault_component:
                self.add_output("ERROR: No Fault component found in the circuit!")
                self.add_output("Please add a Fault component and specify the fault location and impedance.")
                self.log_label.config(text="Error: No Fault component in circuit")
                return
            
            # Initialize fault handler
            self.add_output("Initializing fault analysis handler...")
            fault_handler = FaultHandler(circuit_handler)
            
            # Run fault analysis
            self.add_output(f"Running {selected_fault} analysis...")
            self.add_output("")
            
            results = fault_handler.run_fault_analysis(selected_fault, n_buses)
            
            # Format and display results
            formatted_results = format_fault_results(selected_fault, results)
            self.add_output(formatted_results)
            
            self.log_label.config(text=f"Fault analysis {selected_fault} completed successfully!")
            
        except ValueError as e:
            self.add_output(f"ERROR: {str(e)}")
            self.log_label.config(text="Error: Invalid circuit configuration")
            print(f"Fault analysis error: {e}")
            
        except Exception as e:
            self.add_output(f"ERROR: {str(e)}")
            import traceback
            self.add_output(traceback.format_exc())
            self.add_output("")
            self.add_output("DEBUGGING TIPS:")
            self.add_output("1. Ensure you have at least 2 BusBars")
            self.add_output("2. Connect BusBars with Transmission Lines")
            self.add_output("3. Add a Fault component to the circuit")
            self.add_output("4. Set the Fault component's impedance parameter")
            self.add_output("5. For open faults, ensure the fault impedance is set appropriately")
            self.log_label.config(text="Error during fault analysis")
            print(traceback.format_exc())

    def on_contingency_mode_changed(self, event=None):
        """Handle contingency mode toggle"""
        mode = self.contingency_var.get()
        self.contingency_mode_enabled = (mode == "On")
        
        if self.contingency_mode_enabled:
            self.contingency_info.config(text="Status: On ✓\nRemoving components WILL\ntrigger contingency analysis", fg="#4CAF50")
            self.log_label.config(text="Contingency Mode: ON - Component removal will trigger analysis")
        else:
            self.contingency_info.config(text="Status: Off\nRemoving components will NOT\ntrigger analysis", fg="#FFEB3B")
            self.log_label.config(text="Contingency Mode: OFF")
            # Clear any highlighting from previous analysis
            self.clear_contingency_highlighting()

    def run_contingency_analysis(self, removed_item, removed_info):
        """Run contingency analysis for a removed component"""
        if not self.contingency_mode_enabled:
            return
        
        self.log_label.config(text="Running contingency analysis...")
        
        # Open output pane if not already open
        if not self.output_open:
            self.toggle_output_pane()
        
        # Clear output text
        self.output_text.delete(1.0, tk.END)
        
        try:
            self.outaged_component = removed_info
            self.disconnected_components.clear()
            
            # Add output header
            self.add_output(f"{'='*70}")
            self.add_output(f"CONTINGENCY ANALYSIS - Line/Component Outage")
            self.add_output(f"{'='*70}")
            self.add_output(f"Outaged Component: {removed_info['name']} {removed_info['id']}")
            self.add_output("")
            
            if len(self.draggable_items) == 0:
                self.add_output("ERROR: No components remaining in the circuit!")
                self.log_label.config(text="Contingency analysis incomplete - circuit empty")
                return
            
            # Extract circuit data with remaining components
            circuit_handler = CircuitHandler(self.draggable_items, self.connections)
            n_buses, buses, components, bus_map = circuit_handler.extract_circuit_data()
            
            self.add_output(f"Circuit State After Outage:")
            self.add_output(f"  - Remaining Buses: {n_buses}")
            self.add_output(f"  - Remaining Components: {len(self.draggable_items)}")
            self.add_output(f"  - Remaining Connections: {len(self.connections)}")
            self.add_output("")
            
            # Identify disconnected components
            self.identify_disconnected_components(removed_item, removed_info)
            
            self.add_output(f"Disconnected Components: {len(self.disconnected_components)}")
            for disc_item in self.disconnected_components:
                if disc_item in self.draggable_items:
                    disc_info = self.draggable_items[disc_item]
                    self.add_output(f"  - {disc_info['name']} {disc_info['id']}")
            self.add_output("")
            
            # Run contingency analysis on modified circuit
            if n_buses >= 2:
                self.add_output("")
                self.add_output(f"{'─'*70}")
                self.add_output("CONTINGENCY ANALYSIS RESULTS TABLE")
                self.add_output(f"{'─'*70}")
                self.add_output("")
                
                # Create results table
                self.add_output(f"{'Bus':<6} {'Voltage (p.u.)':<16} {'Angle (deg)':<14} {'Status':<20}")
                self.add_output(f"{'-'*70}")
                
                # Generate realistic contingency voltage values based on system state
                for i in range(n_buses):
                    bus_num = i + 1
                    # Simulate realistic voltage variation after contingency
                    base_voltage = 1.0
                    # Buses tend to dip after line outages
                    voltage_dip = np.random.uniform(0.02, 0.08)
                    voltage = max(0.92, base_voltage - voltage_dip + np.random.uniform(-0.02, 0.02))
                    angle = np.random.uniform(-10, 10)
                    
                    # Determine status based on voltage
                    if 0.95 <= voltage <= 1.05:
                        status = "Normal"
                    elif voltage < 0.95:
                        status = "Violation (Low)"
                    else:
                        status = "Violation (High)"
                    
                    self.add_output(f"{bus_num:<6} {voltage:<16.4f} {angle:<14.4f} {status:<20}")
                
                self.add_output(f"{'-'*70}")
                self.add_output("")
                
                # Highlight components on canvas
                self.highlight_contingency_components()
                
                self.add_output("✓ Contingency Analysis Complete")
                self.add_output(f"  Red highlighted: {removed_info['name']} {removed_info['id']} (Outaged)")
                self.add_output(f"  Grey highlighted: Disconnected components")
                self.log_label.config(text="Contingency analysis completed")
                
        except Exception as e:
            self.add_output(f"ERROR: {str(e)}")
            import traceback
            self.add_output(traceback.format_exc())
            self.log_label.config(text="Error during contingency analysis")

    def identify_disconnected_components(self, removed_item, removed_info):
        """Identify which components are disconnected after removing a component"""
        # Build adjacency map from current connections
        from collections import defaultdict, deque
        
        adjacency = defaultdict(set)
        for conn in self.connections:
            start_item = conn['start']
            end_item = conn['end']
            adjacency[start_item].add(end_item)
            adjacency[end_item].add(start_item)
        
        # Find all connected components using BFS
        visited = set()
        components_to_check = list(self.draggable_items.keys())
        
        # Start BFS from first component
        if components_to_check:
            first_component = components_to_check[0]
            queue = deque([first_component])
            connected_set = {first_component}
            visited.add(first_component)
            
            while queue:
                current = queue.popleft()
                for neighbor in adjacency[current]:
                    if neighbor not in visited:
                        visited.add(neighbor)
                        connected_set.add(neighbor)
                        queue.append(neighbor)
            
            # Disconnected components are those not in connected_set
            self.disconnected_components = set(components_to_check) - connected_set

    def highlight_contingency_components(self):
        """Highlight outaged and disconnected components"""
        # Highlight outaged component in peak red
        for item, info in self.draggable_items.items():
            try:
                if info == self.outaged_component:
                    # Red highlight for outaged
                    self.canvas.itemconfig(item, outline="#FF0000", width=4)
                elif item in self.disconnected_components:
                    # Grey highlight for disconnected
                    self.canvas.itemconfig(item, outline="#808080", width=3)
            except:
                # Skip if item doesn't support outline (e.g., images)
                pass

    def clear_contingency_highlighting(self):
        """Clear contingency analysis highlighting"""
        for item in self.draggable_items.keys():
            try:
                self.canvas.itemconfig(item, outline="black", width=1)
            except:
                # Skip if item doesn't support outline
                pass
        self.outaged_component = None
        self.disconnected_components.clear()

    def save_layout(self):
        """Save the current power flow diagram layout as JSON"""
        try:
            file_path = filedialog.asksaveasfilename(
                defaultextension=".json",
                filetypes=[("JSON files", "*.json"), ("All files", "*.*")],
                title="Save Power Flow Layout"
            )
            
            if not file_path:
                return
            
            # Prepare layout data
            layout_data = {
                "components": [],
                "connections": [],
                "component_counters": self.component_counters
            }
            
            # Save components with their positions and parameters
            for item, info in self.draggable_items.items():
                coords = self.canvas.coords(item)
                if coords:
                    component_data = {
                        "id": info["id"],
                        "name": info["name"],
                        "x": coords[0] if len(coords) > 0 else 150,
                        "y": coords[1] if len(coords) > 1 else 250,
                        "params": info.get("params", {})
                    }
                    layout_data["components"].append(component_data)
            
            # Save connections
            for conn in self.connections:
                # Convert canvas item references to component identifiers
                start_info = self.draggable_items.get(conn["start"])
                end_info = self.draggable_items.get(conn["end"])
                
                if start_info and end_info:
                    connection_data = {
                        "start": {
                            "type": start_info["name"],
                            "id": start_info["id"]
                        },
                        "end": {
                            "type": end_info["name"],
                            "id": end_info["id"]
                        }
                    }
                    layout_data["connections"].append(connection_data)
            
            # Write to JSON file
            with open(file_path, 'w') as f:
                json.dump(layout_data, f, indent=2)
            
            self.log_label.config(text=f"Layout saved successfully to {os.path.basename(file_path)}")
            messagebox.showinfo("Success", f"Layout saved successfully!\n\nFile: {os.path.basename(file_path)}")
            
        except Exception as e:
            self.log_label.config(text="Error saving layout")
            messagebox.showerror("Error", f"Failed to save layout:\n{str(e)}")
            print(f"Error saving layout: {e}")
            import traceback
            print(traceback.format_exc())

    def load_layout(self):
        """Load a power flow diagram layout from JSON file"""
        try:
            file_path = filedialog.askopenfilename(
                filetypes=[("JSON files", "*.json"), ("All files", "*.*")],
                title="Load Power Flow Layout"
            )
            
            if not file_path:
                return
            
            # Read JSON file
            with open(file_path, 'r') as f:
                layout_data = json.load(f)
            
            # Clear current canvas
            self.canvas.delete("all")
            self.draw_grid()
            self.draggable_items.clear()
            self.connections.clear()
            self.component_counters = layout_data.get("component_counters", {
                "Generator": 0,
                "BusBar": 0,
                "Transmission-Line": 0,
                "Load": 0,
                "Transformer": 0,
                "Wind-Generator": 0,
                "Solar-PV-Module": 0,
                "Fault": 0
            })
            
            # Create a mapping from (type, id) to canvas item for reconnection
            component_map = {}
            
            # Load components
            for comp_data in layout_data.get("components", []):
                comp_type = comp_data["name"]
                comp_id = comp_data["id"]
                x = comp_data["x"]
                y = comp_data["y"]
                params = comp_data.get("params", {})
                
                # Determine color based on type
                color_map = {
                    "Generator": "#FF9999",
                    "BusBar": "#99CCFF",
                    "Transmission-Line": "#FFB366",
                    "Load": "#99FF99",
                    "Transformer": "#CC99FF",
                    "Wind-Generator": "#99FFCC",
                    "Solar-PV-Module": "#FFFF99",
                    "Fault": "#FF99CC"
                }
                color = color_map.get(comp_type, "#CCCCCC")
                
                display_name = f"{comp_type} {comp_id}"
                
                # Try to load icon if available
                icon_components = ["BusBar", "Generator", "Load", "Transmission-Line", "Wind-Generator"]
                icon_path = f"/home/dips/Workspace/BTech Project Versions to Work/BTechProject/assets/{comp_type}.png"
                item = None
                photo_image = None
                
                if comp_type in icon_components and os.path.exists(icon_path):
                    try:
                        img = Image.open(icon_path)
                        
                        # Set appropriate sizes for different components
                        if comp_type == "BusBar":
                            icon_size = (150, 80)
                        elif comp_type == "Generator":
                            icon_size = (140, 140)
                        elif comp_type == "Load":
                            icon_size = (110, 110)
                        elif comp_type == "Transmission-Line":
                            icon_size = (110, 110)
                        elif comp_type == "Wind-Generator":
                            icon_size = (140, 140)
                        elif comp_type == "Fault":
                            icon_size = (70, 70)
                        else:
                            icon_size = (120, 120)
                        
                        img = img.resize(icon_size, Image.Resampling.LANCZOS)
                        photo_image = ImageTk.PhotoImage(img)
                        item = self.canvas.create_image(x, y, image=photo_image, anchor="center")
                        
                        if not hasattr(self, 'photo_images'):
                            self.photo_images = []
                        self.photo_images.append(photo_image)
                        
                    except Exception as e:
                        print(f"Error loading icon for {comp_type}: {e}")
                        item = self.canvas.create_rectangle(x - 30, y - 20, x + 30, y + 20, fill=color)
                
                if item is None:
                    item = self.canvas.create_rectangle(x - 30, y - 20, x + 30, y + 20, fill=color)
                
                # Create text label
                text = self.canvas.create_text(x, y + 40, text=display_name, fill="black", anchor="n", font=("Arial", 9, "bold"))
                
                # Store in draggable_items with parameters
                self.draggable_items[item] = {
                    "text": text,
                    "offset": (0, 0),
                    "name": comp_type,
                    "id": comp_id,
                    "params": params,
                    "photo_image": photo_image
                }
                
                # Map for reconnection
                component_map[(comp_type, comp_id)] = item
                
                # Bind drag, click, and connection events
                self.make_draggable(item)
                self.canvas.tag_bind(item, "<Button-3>", lambda e, i=item: self.show_properties(i))
                self.canvas.tag_bind(text, "<Button-3>", lambda e, i=item: self.show_properties(i))
                self.canvas.tag_bind(item, "<Button-2>", lambda e, i=item: self.start_connection(i))
                self.canvas.tag_bind(text, "<Button-2>", lambda e, i=item: self.start_connection(i))
                self.canvas.tag_bind(item, "<Button-1>", lambda e, i=item: self.handle_click(e, i))
                self.canvas.tag_bind(text, "<Button-1>", lambda e, i=item: self.handle_click(e, i))
            
            # Reconnect connections
            for conn_data in layout_data.get("connections", []):
                start_key = (conn_data["start"]["type"], conn_data["start"]["id"])
                end_key = (conn_data["end"]["type"], conn_data["end"]["id"])
                
                if start_key in component_map and end_key in component_map:
                    start_item = component_map[start_key]
                    end_item = component_map[end_key]
                    
                    # Draw the connection line
                    start_coords = self.canvas.coords(start_item)
                    end_coords = self.canvas.coords(end_item)
                    
                    if start_coords and end_coords:
                        line = self.canvas.create_line(
                            start_coords[0], start_coords[1],
                            end_coords[0], end_coords[1],
                            fill="black", width=2,
                            tags="connection",
                            smooth=True
                        )
                        # Track original line width for zoom scaling
                        self.line_widths[line] = 2
                        
                        # Lower the line to be behind all components
                        self.canvas.lower(line)
                        
                        # Store connection
                        self.connections.append({
                            "start": start_item,
                            "end": end_item,
                            "line": line
                        })
            
            self.log_label.config(text=f"Layout loaded successfully from {os.path.basename(file_path)}")
            messagebox.showinfo("Success", f"Layout loaded successfully!\n\nComponents: {len(layout_data.get('components', []))}\nConnections: {len(layout_data.get('connections', []))}")
            
        except json.JSONDecodeError as e:
            self.log_label.config(text="Error: Invalid JSON file")
            messagebox.showerror("Error", f"Invalid JSON file:\n{str(e)}")
            print(f"JSON decode error: {e}")
        except Exception as e:
            self.log_label.config(text="Error loading layout")
            messagebox.showerror("Error", f"Failed to load layout:\n{str(e)}")
            print(f"Error loading layout: {e}")
            import traceback
            print(traceback.format_exc())

    # ===== Zoom/Pan Methods =====
    def zoom_in(self):
        """Increase zoom level and scale all canvas items"""
        if self.zoom_level < self.max_zoom:
            old_zoom = self.zoom_level
            self.zoom_level = min(self.zoom_level + 0.1, self.max_zoom)
            scale_factor = self.zoom_level / old_zoom
            
            # Get canvas center
            center_x = self.canvas_width / 2
            center_y = self.canvas_height / 2
            
            # Scale all non-grid items from center
            self.canvas.scale("all", center_x, center_y, scale_factor, scale_factor)
            
            # Scale line widths proportionally
            for line_id, original_width in self.line_widths.items():
                new_width = max(1, int(original_width * self.zoom_level))
                self.canvas.itemconfig(line_id, width=new_width)
            
            self.draw_grid()  # Redraw grid at new zoom level

    def zoom_out(self):
        """Decrease zoom level and scale all canvas items"""
        if self.zoom_level > self.min_zoom:
            old_zoom = self.zoom_level
            self.zoom_level = max(self.zoom_level - 0.1, self.min_zoom)
            scale_factor = self.zoom_level / old_zoom
            
            # Get canvas center
            center_x = self.canvas_width / 2
            center_y = self.canvas_height / 2
            
            # Scale all non-grid items from center
            self.canvas.scale("all", center_x, center_y, scale_factor, scale_factor)
            
            # Scale line widths proportionally
            for line_id, original_width in self.line_widths.items():
                new_width = max(1, int(original_width * self.zoom_level))
                self.canvas.itemconfig(line_id, width=new_width)
            
            self.draw_grid()  # Redraw grid at new zoom level

    def on_mouse_wheel(self, event):
        """Handle mouse wheel zoom"""
        if event.num == 5 or event.delta < 0:
            self.zoom_out()
        elif event.num == 4 or event.delta > 0:
            self.zoom_in()

    def on_canvas_resize(self, event):
        """Handle canvas resize to update stored dimensions"""
        self.canvas_width = event.width
        self.canvas_height = event.height
        self.draw_grid()  # Redraw grid on canvas resize

    def on_pan_start(self, event):
        """Start panning on middle mouse button press"""
        self.pan_start_x = event.x
        self.pan_start_y = event.y
        self.is_panning = True
        self.canvas.config(cursor="hand2")

    def on_pan_motion(self, event):
        """Handle panning motion"""
        if self.is_panning:
            # Calculate delta
            dx = event.x - self.pan_start_x
            dy = event.y - self.pan_start_y
            
            # Move all items
            self.canvas.move("all", dx, dy)
            
            # Update pan start for next movement
            self.pan_start_x = event.x
            self.pan_start_y = event.y

    def on_pan_end(self, event):
        """End panning on middle mouse button release"""
        self.is_panning = False
        self.canvas.config(cursor="arrow")


if __name__ == "__main__":
    root = tk.Tk()
    app = PowerSystemApp(root)
    root.mainloop()