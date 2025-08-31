class Cell {
  // The value of the cell (1-9), or null if empty
  int? value;
  
  // Whether the cell is a fixed part of the puzzle (true) or user-editable (false)
  bool isFixed;
  
  // List of candidate values (1-9) for the cell
  List<int> candidates;
  
  // Whether the cell is currently selected
  bool isSelected;
  
  // Constructor
  Cell({this.value, this.isFixed = false}) : 
    candidates = value == null ? List.generate(9, (index) => index + 1) : [],
    isSelected = false;
  
  // Copy constructor
  Cell.copy(Cell other) : 
    value = other.value, 
    isFixed = other.isFixed,
    candidates = List.from(other.candidates),
    isSelected = other.isSelected;
    
  // Method to check if the cell is empty
  bool get isEmpty => value == null;
  
  // Method to check if the cell has a value
  bool get hasValue => value != null;
  
  // Method to clear the cell (only if it's not fixed)
  void clear() {
    if (!isFixed) {
      value = null;
      // Reset candidates when clearing
      candidates = List.generate(9, (index) => index + 1);
    }
  }
  
  // Method to set a value (only if it's not fixed)
  bool setValue(int? newValue) {
    if (!isFixed) {
      value = newValue;
      // Clear candidates when setting a value
      if (newValue != null) {
        candidates.clear();
      }
      return true;
    }
    return false;
  }
  
  // Method to remove a candidate
  void removeCandidate(int candidate) {
    if (!isFixed && candidates.contains(candidate)) {
      candidates.remove(candidate);
    }
  }
}