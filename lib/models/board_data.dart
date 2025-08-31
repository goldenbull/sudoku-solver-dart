import 'cell.dart';

class BoardData {
  // The 9x9 grid representing the Sudoku board
  // Each cell can be empty or contain a value
  List<List<Cell>> grid;

  // Constructor to initialize an empty board
  BoardData.empty()
      : grid = List.generate(
          9,
          (i) => List.generate(9, (j) => Cell()),
        );

  // Constructor to initialize with a predefined grid
  BoardData(List<List<int?>> initialGrid)
      : grid = List.generate(9, (i) {
          return List.generate(9, (j) {
            return Cell(
              value: initialGrid[i][j],
              isFixed: initialGrid[i][j] != null,
            );
          });
        }) {
    updateCandidates();
  }

  // Method to check if a number can be placed at a given position
  bool isValidPlacement(int row, int col, int number) {
    // Check row
    for (int i = 0; i < 9; i++) {
      if (grid[row][i].value == number) {
        return false;
      }
    }

    // Check column
    for (int i = 0; i < 9; i++) {
      if (grid[i][col].value == number) {
        return false;
      }
    }

    // Check 3x3 box
    int boxRow = row - row % 3;
    int boxCol = col - col % 3;
    for (int i = boxRow; i < boxRow + 3; i++) {
      for (int j = boxCol; j < boxCol + 3; j++) {
        if (grid[i][j].value == number) {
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
        if (grid[i][j].isEmpty) {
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
        if (grid[i][j].hasValue) {
          int number = grid[i][j].value!;
          // Temporarily remove the number
          int? originalValue = grid[i][j].value;
          grid[i][j].value = null;
          bool valid = isValidPlacement(i, j, number);
          // Restore the number
          grid[i][j].value = originalValue;
          if (!valid) {
            return false;
          }
        }
      }
    }
    return true;
  }
  
  // Method to update candidates for all cells based on current values
  void updateCandidates() {
    // Reset all candidates for empty cells
    for (int i = 0; i < 9; i++) {
      for (int j = 0; j < 9; j++) {
        if (grid[i][j].isEmpty) {
          grid[i][j].candidates = List.generate(9, (index) => index + 1);
        }
      }
    }
    
    // Remove candidates based on filled cells
    for (int i = 0; i < 9; i++) {
      for (int j = 0; j < 9; j++) {
        if (grid[i][j].hasValue) {
          int value = grid[i][j].value!;
          removeCandidatesForRow(i, value);
          removeCandidatesForColumn(j, value);
          removeCandidatesForBox(i, j, value);
        }
      }
    }
  }
  
  // Helper method to remove candidates from a row
  void removeCandidatesForRow(int row, int value) {
    for (int j = 0; j < 9; j++) {
      grid[row][j].removeCandidate(value);
    }
  }
  
  // Helper method to remove candidates from a column
  void removeCandidatesForColumn(int col, int value) {
    for (int i = 0; i < 9; i++) {
      grid[i][col].removeCandidate(value);
    }
  }
  
  // Helper method to remove candidates from a 3x3 box
  void removeCandidatesForBox(int row, int col, int value) {
    int boxRow = row - row % 3;
    int boxCol = col - col % 3;
    for (int i = boxRow; i < boxRow + 3; i++) {
      for (int j = boxCol; j < boxCol + 3; j++) {
        grid[i][j].removeCandidate(value);
      }
    }
  }
}