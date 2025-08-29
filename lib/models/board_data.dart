class BoardData {
  // The 9x9 grid representing the Sudoku board
  // null values represent empty cells
  List<List<int?>> grid;

  // Constructor to initialize an empty board
  BoardData.empty()
      : grid = List.generate(
          9,
          (i) => List.generate(9, (j) => null),
        );

  // Constructor to initialize with a predefined grid
  BoardData(this.grid);

  // Method to check if a number can be placed at a given position
  bool isValidPlacement(int row, int col, int number) {
    // Check row
    for (int i = 0; i < 9; i++) {
      if (grid[row][i] == number) {
        return false;
      }
    }

    // Check column
    for (int i = 0; i < 9; i++) {
      if (grid[i][col] == number) {
        return false;
      }
    }

    // Check 3x3 box
    int boxRow = row - row % 3;
    int boxCol = col - col % 3;
    for (int i = boxRow; i < boxRow + 3; i++) {
      for (int j = boxCol; j < boxCol + 3; j++) {
        if (grid[i][j] == number) {
          return false;
        }
      }
    }

    return true;
  }

  // Method to check if the board is completely filled
  bool isComplete() {
    for (int i = 0; i < 9; i++) {
      for (int j = 0; j < 9; j++) {
        if (grid[i][j] == null) {
          return false;
        }
      }
    }
    return true;
  }

  // Method to check if the board is valid (no conflicts)
  bool isValid() {
    for (int i = 0; i < 9; i++) {
      for (int j = 0; j < 9; j++) {
        if (grid[i][j] != null) {
          int number = grid[i][j]!;
          grid[i][j] = null; // Temporarily remove the number
          bool valid = isValidPlacement(i, j, number);
          grid[i][j] = number; // Restore the number
          if (!valid) {
            return false;
          }
        }
      }
    }
    return true;
  }
}