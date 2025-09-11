from kivy.lang import Builder
from kivy.core.window import Window
from kivy.uix.label import Label
from kivy.uix.widget import Widget
from kivy.graphics import Color, Ellipse, Rectangle
from kivymd.app import MDApp

Window.size = (420, 820)  


class GridCanvas(Widget):
    """White dotted grid background for drawing area"""

    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.bind(size=self.update_canvas, pos=self.update_canvas)

    def update_canvas(self, *args):
        self.canvas.before.clear()
        with self.canvas.before:

            Color(1, 1, 1, 1)
            Rectangle(pos=self.pos, size=self.size)

            Color(0.85, 0.85, 0.85, 1)
            step = 25
            r = 2
            for x in range(0, int(self.width), step):
                for y in range(0, int(self.height), step):
                    Ellipse(pos=(self.x + x, self.y + y), size=(r, r))



from kivy.uix.image import Image
from kivy.uix.behaviors import DragBehavior
from kivy.uix.scatter import Scatter

# Custom Scatter to allow edge touches for drawer opening
class CanvasScatter(Scatter):
    def on_touch_down(self, touch):
        # Allow touches near left/right edge to pass through for drawer
        margin = 48  # px
        if touch.x < margin or touch.x > self.width - margin:
            return False
        return super().on_touch_down(touch)



class DraggableComponent(DragBehavior, Image):
    def __init__(self, comp_name, app=None, **kwargs):
        self._lines = []
        super().__init__(**kwargs)
        self.comp_name = comp_name
        self.source = f"assets/{comp_name.lower().replace('-', '_')}.png"
        self.size_hint = (None, None)
        self.size = (48, 48)
        self.pos = (150, 150)
        self.drag_timeout = 1000000
        self.drag_distance = 1
        self.app = app

    def on_touch_down(self, touch):
        if self.collide_point(*touch.pos):
            if self.app and self.app.connection_mode:
                self.app.select_for_connection(self)
        return super().on_touch_down(touch)

    def move_lines(self):
        for line in self._lines:
            line.update_pos()

    def on_pos(self, *args):
        self.move_lines()

    def on_size(self, *args):
        self.move_lines()

from kivy.uix.widget import Widget
from kivy.graphics import Color, Line

class TransmissionLine(Widget):
    def __init__(self, comp_a, comp_b, **kwargs):
        super().__init__(**kwargs)
        self.comp_a = comp_a
        self.comp_b = comp_b
        comp_a._lines.append(self)
        comp_b._lines.append(self)
        self.update_pos()

    def update_pos(self):
        self.canvas.clear()
        with self.canvas:
            Color(0.2, 0.5, 1, 1)
            ax, ay = self.comp_a.center
            bx, by = self.comp_b.center
            Line(points=[ax, ay, bx, by], width=2)



class MainApp(MDApp):
    def build(self):
        self.title = "Power System Mobile App"
        self.connection_mode = False
        self.connection_selection = []
        self.components = []
        self.generator_count = 0
        return Builder.load_file("ui/screens.kv")

    # def get_canvas_overlay(self):
    #     scatter = self.root.ids.get('canvas_scatter', None)
    #     if scatter:
    #         for child in scatter.children:
    #             if hasattr(child, 'ids') and 'canvas_overlay' in child.ids:
    #                 return child.ids['canvas_overlay']
    #     return None

    def get_canvas_overlay(self):
        return self.root.ids.canvas_overlay    # updated


    def on_fab_click(self):
        label = Label(text="🚌 Bus", pos=(100, 100))
        overlay = self.get_canvas_overlay()
        if overlay:
            overlay.add_widget(label)
        self.log_command("Added Bus via FAB")

    def open_file(self):
        self.log_command("Open File clicked")

    def simulate(self):
        self.log_command("Simulate clicked")

    def phasor(self):
        self.log_command("Phasor clicked")

    def lvrt(self):
        self.log_command("LVRT clicked")

    def info(self):
        self.log_command("Info clicked")


    def add_component(self, comp_name):
        self.log_command(f"Component selected: {comp_name}")
        if comp_name == "Transmission-Line":
            self.connection_mode = True
            self.connection_selection = []
            self.log_command("Select two components to connect with Transmission Line.")
        else:
            # For Generator, increment count and add numeric id
            if comp_name == "Generator":
                self.generator_count += 1
                display_name = f"Generator {self.generator_count}"
            else:
                display_name = comp_name
            comp_icon = DraggableComponent(comp_name, app=self)
            comp_icon.display_name = display_name
            overlay = self.get_canvas_overlay()
            if overlay:
                overlay.add_widget(comp_icon)
                # Add label for numeric id if Generator
                if comp_name == "Generator":
                    from kivy.uix.label import Label
                    label = Label(text=display_name, size_hint=(None, None), size=(70, 20), pos=(comp_icon.x, comp_icon.y - 20), color=(0,0,0,1))
                    comp_icon.add_widget(label)
                print("Adding component at:", comp_icon.pos)
            else:
                print("ERROR: canvas_overlay not found")
            self.components.append(comp_icon)

    def select_for_connection(self, comp):
        if comp not in self.components:
            return
        self.connection_selection.append(comp)
        self.log_command(f"Selected {comp.comp_name} for connection.")
        if len(self.connection_selection) == 2:
            line = TransmissionLine(self.connection_selection[0], self.connection_selection[1])
            overlay = self.get_canvas_overlay()
            if overlay:
                overlay.add_widget(line)
            self.log_command(f"Connected {self.connection_selection[0].comp_name} to {self.connection_selection[1].comp_name}.")
            self.connection_mode = False
            self.connection_selection = []

    def run_gauss_seidel(self):
        self.log_command("Running Gauss-Seidel...")

    def show_results(self):
        self.root.ids.results_area.text = "Iterations: 5\nVoltages: [1.0, 0.98, 1.02]"

    def log_command(self, msg):
        """Append message to right drawer logs"""
        try:
            log_field = self.root.ids.right_drawer.children[0].ids.command_area
        except Exception:
            log_field = self.root.ids.get('command_area', None)
        if log_field:
            log_field.text += f"\n{msg}"


if __name__ == "__main__":
    MainApp().run()



