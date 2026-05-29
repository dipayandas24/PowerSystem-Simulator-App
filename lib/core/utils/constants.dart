class AppConstants {
  // Canvas
  static const double canvasWidth = 440.0;
  static const double canvasHeight = 760.0;
  static const double minZoom = 0.5;
  static const double maxZoom = 3.0;
  static const double zoomStep = 0.1;
  static const int originalGridSpacing = 25;
  static const int minGridSpacing = 5;

  // UI Dimensions
  static const double drawerWidth = 180.0;
  static const double outputPaneHeight = 280.0;
  static const int topBarHeight = 50;
  static const int bottomStatusHeight = 50;

  // Animation Durations
  static const Duration drawerAnimationDuration = Duration(milliseconds: 200);
  static const Duration outputPaneAnimationDuration = Duration(milliseconds: 300);

  // Component Types
  static const String componentGenerator = "Generator";
  static const String componentBusBar = "BusBar";
  static const String componentTransmissionLine = "Transmission-Line";
  static const String componentLoad = "Load";
  static const String componentTransformer = "Transformer";
  static const String componentWindGenerator = "Wind-Generator";
  static const String componentSolarPV = "Solar-PV-Module";
  static const String componentFault = "Fault";

  // Load Flow Methods
  static const List<String> loadFlowMethods = [
    "Y-Bus Calculation",
    "Z-Bus Calculation",
    "Gauss-Seidel LF",
    "Newton-Raphson LF",
    "Decoupled LF",
    "Fast Decoupled LF",
  ];

  // Fault Types
  static const List<String> faultTypes = [
    "S.Fault - LLL",
    "S.Fault - LLLG",
    "US.Fault - LG - SLG",
    "US.Fault - LL",
    "US.Fault - LLG - DLG",
    "US.Fault - 1-ph OPEN",
    "US.Fault - 2-ph OPEN",
  ];

  // Backend API
  static const String apiBaseUrl = "http://localhost:5000";
  static const String apiLoadFlow = "/api/load-flow";
  static const String apiFaultAnalysis = "/api/fault-analysis";
  static const String apiExtractCircuit = "/api/extract-circuit";
}
