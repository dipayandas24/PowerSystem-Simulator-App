class MatrixUtils {
  static List<List<double>> identity(int n) {
    return List.generate(
      n,
      (i) => List.generate(
        n,
        (j) => i == j ? 1.0 : 0.0,
      ),
    );
  }

  static List<List<double>> inverse(
    List<List<double>> matrix,
  ) {
    final n = matrix.length;

    final a = matrix
        .map((row) => List<double>.from(row))
        .toList();

    final inv = identity(n);

    for (int i = 0; i < n; i++) {
      double pivot = a[i][i];

      if (pivot.abs() < 1e-12) {
        throw Exception(
          'Matrix is singular.',
        );
      }

      for (int j = 0; j < n; j++) {
        a[i][j] /= pivot;
        inv[i][j] /= pivot;
      }

      for (int k = 0; k < n; k++) {
        if (k == i) continue;

        final factor = a[k][i];

        for (int j = 0; j < n; j++) {
          a[k][j] -= factor * a[i][j];
          inv[k][j] -= factor * inv[i][j];
        }
      }
    }

    return inv;
  }

  static List<double> multiplyMatrixVector(
    List<List<double>> matrix,
    List<double> vector,
  ) {
    final result =
        List<double>.filled(matrix.length, 0);

    for (int i = 0; i < matrix.length; i++) {
      for (int j = 0; j < vector.length; j++) {
        result[i] += matrix[i][j] * vector[j];
      }
    }

    return result;
  }

  static List<double> solve(
    List<List<double>> jacobian,
    List<double> mismatch,
  ) {
    final inverseJ =
        inverse(jacobian);

    return multiplyMatrixVector(
      inverseJ,
      mismatch,
    );
  }
}