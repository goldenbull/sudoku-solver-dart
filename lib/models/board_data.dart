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
  
  // Method to find unique candidates in rows, columns, and boxes
  Map<String, Set<int>> findUniqueCandidates() {
    Map<String, Set<int>> uniqueCandidates = {};
    
    // Check rows for unique candidates
    for (int row = 0; row < 9; row++) {
      // Count occurrences of each candidate in the row
      Map<int, int> candidateCount = {};
      List<Cell> emptyCells = [];
      
      // Collect empty cells and count candidates
      for (int col = 0; col < 9; col++) {
        if (grid[row][col].isEmpty) {
          emptyCells.add(grid[row][col]);
          for (int candidate in grid[row][col].candidates) {
            candidateCount[candidate] = (candidateCount[candidate] ?? 0) + 1;
          }
        }
      }
      
      // Find candidates that appear only once
      for (int candidate in candidateCount.keys) {
        if (candidateCount[candidate] == 1) {
          uniqueCandidates['row_$row'] = (uniqueCandidates['row_$row'] ?? <int>{})..add(candidate);
        }
      }
    }
    
    // Check columns for unique candidates
    for (int col = 0; col < 9; col++) {
      // Count occurrences of each candidate in the column
      Map<int, int> candidateCount = {};
      List<Cell> emptyCells = [];
      
      // Collect empty cells and count candidates
      for (int row = 0; row < 9; row++) {
        if (grid[row][col].isEmpty) {
          emptyCells.add(grid[row][col]);
          for (int candidate in grid[row][col].candidates) {
            candidateCount[candidate] = (candidateCount[candidate] ?? 0) + 1;
          }
        }
      }
      
      // Find candidates that appear only once
      for (int candidate in candidateCount.keys) {
        if (candidateCount[candidate] == 1) {
          uniqueCandidates['col_$col'] = (uniqueCandidates['col_$col'] ?? <int>{})..add(candidate);
        }
      }
    }
    
    // Check boxes for unique candidates
    for (int boxRow = 0; boxRow < 3; boxRow++) {
      for (int boxCol = 0; boxCol < 3; boxCol++) {
        // Count occurrences of each candidate in the box
        Map<int, int> candidateCount = {};
        List<Cell> emptyCells = [];
        
        // Collect empty cells and count candidates
        for (int i = boxRow * 3; i < boxRow * 3 + 3; i++) {
          for (int j = boxCol * 3; j < boxCol * 3 + 3; j++) {
            if (grid[i][j].isEmpty) {
              emptyCells.add(grid[i][j]);
              for (int candidate in grid[i][j].candidates) {
                candidateCount[candidate] = (candidateCount[candidate] ?? 0) + 1;
              }
            }
          }
        }
        
        // Find candidates that appear only once
        for (int candidate in candidateCount.keys) {
          if (candidateCount[candidate] == 1) {
            uniqueCandidates['box_${boxRow}_$boxCol'] = (uniqueCandidates['box_${boxRow}_$boxCol'] ?? <int>{})..add(candidate);
          }
        }
      }
    }
    
    return uniqueCandidates;
  }
}