import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/custom_app_bar.dart';
import '../models/board_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Initialize a BoardData object with an empty grid
  late BoardData boardData;

  // Track the currently selected cell
  int? selectedRow;
  int? selectedCol;

  // Focus node for handling keyboard events
  final FocusNode _focusNode = FocusNode();

  // List to store keyboard events
  final List<String> _keyboardEvents = [];

  @override
  void initState() {
    super.initState();
    boardData = BoardData.empty();

    // Request focus after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  // Method to reset the board to an empty state
  void _resetBoard() {
    setState(() {
      boardData = BoardData.empty();
      selectedRow = null;
      selectedCol = null;
    });
  }

  // Method to select a cell
  void _selectCell(int row, int col) {
    setState(() {
      // Deselect the previously selected cell
      if (selectedRow != null && selectedCol != null) {
        boardData.grid[selectedRow!][selectedCol!].isSelected = false;
      }

      // Select the new cell
      boardData.grid[row][col].isSelected = true;
      selectedRow = row;
      selectedCol = col;
    });
  }

  // Method to fill the selected cell with a number
  void _fillCell(int number) {
    if (selectedRow != null && selectedCol != null) {
      // Check if the number is in the cell's candidates list
      if (boardData.grid[selectedRow!][selectedCol!].candidates.contains(number)) {
        setState(() {
          // Set the value in the board data
          boardData.grid[selectedRow!][selectedCol!].setValue(number);
          // Update candidates for all cells
          boardData.updateCandidates();
        });
      }
    }
  }

  // Method to erase the value of the selected cell
  void _eraseCell() {
    if (selectedRow != null && selectedCol != null) {
      // Check if the cell is not fixed (user-editable)
      if (!boardData.grid[selectedRow!][selectedCol!].isFixed) {
        setState(() {
          // Clear the cell
          boardData.grid[selectedRow!][selectedCol!].clear();
          // Update candidates for all cells
          boardData.updateCandidates();
        });
      }
    }
  }

  // Method to get the background color for a cell based on its state
  Color? _getCellBackgroundColor(int row, int col) {
    // If cell is empty and has no candidates, make it red
    if (boardData.grid[row][col].isEmpty && boardData.grid[row][col].candidates.isEmpty) {
      return Colors.red.withValues(alpha: 0.3);
    }

    // If cell is empty and has only one candidate, make it green
    if (boardData.grid[row][col].isEmpty && boardData.grid[row][col].candidates.length == 1) {
      return Colors.green.withValues(alpha: 0.3);
    }

    // Default background (no color)
    return null;
  }

  // Method to get unique candidates for a cell
  Set<int> _getUniqueCandidates(int row, int col) {
    // Get all unique candidates
    Map<String, Set<int>> uniqueCandidates = boardData.findUniqueCandidates();
    Set<int> cellUniqueCandidates = <int>{};

    // Check if this cell's candidates include any unique candidates in its row
    Set<int>? rowUnique = uniqueCandidates['row_$row'];
    if (rowUnique != null) {
      for (int candidate in rowUnique) {
        if (boardData.grid[row][col].candidates.contains(candidate)) {
          cellUniqueCandidates.add(candidate);
        }
      }
    }

    // Check if this cell's candidates include any unique candidates in its column
    Set<int>? colUnique = uniqueCandidates['col_$col'];
    if (colUnique != null) {
      for (int candidate in colUnique) {
        if (boardData.grid[row][col].candidates.contains(candidate)) {
          cellUniqueCandidates.add(candidate);
        }
      }
    }

    // Check if this cell's candidates include any unique candidates in its box
    int boxRow = row ~/ 3;
    int boxCol = col ~/ 3;
    Set<int>? boxUnique = uniqueCandidates['box_${boxRow}_$boxCol'];
    if (boxUnique != null) {
      for (int candidate in boxUnique) {
        if (boardData.grid[row][col].candidates.contains(candidate)) {
          cellUniqueCandidates.add(candidate);
        }
      }
    }

    return cellUniqueCandidates;
  }

  // Method to move selection with arrow keys
  void _moveSelection(KeyEvent event) {
    if (selectedRow == null || selectedCol == null) {
      // If no cell is selected, select the first cell (0,0)
      _selectCell(0, 0);
      return;
    }

    int newRow = selectedRow!;
    int newCol = selectedCol!;

    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      newRow = (newRow - 1) % 9;
      if (newRow < 0) newRow = 8;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      newRow = (newRow + 1) % 9;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      newCol = (newCol - 1) % 9;
      if (newCol < 0) newCol = 8;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      newCol = (newCol + 1) % 9;
    }

    _selectCell(newRow, newCol);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 标题
      appBar: CustomAppBar(title: '数独助手'),
      // 主体，
      body: Row(
        children: [
          // left panel: sudoku grid with focus support
          Expanded(
              child: Focus(
                  focusNode: _focusNode,
                  autofocus: true,
                  onKeyEvent: (node, event) {
                    // Add event to the list
                    setState(() {
                      _keyboardEvents.add('${event.runtimeType}: ${event.logicalKey.keyLabel}');
                      // Keep only the last 10 events
                      if (_keyboardEvents.length > 10) {
                        _keyboardEvents.removeAt(0);
                      }
                    });

                    if (event is KeyDownEvent) {
                      if ([LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight]
                          .contains(event.logicalKey)) {
                        _moveSelection(event);
                        return KeyEventResult.handled;
                      }

                      // Handle Delete key
                      if (event.logicalKey == LogicalKeyboardKey.delete) {
                        _eraseCell();
                        return KeyEventResult.handled;
                      }

                      // Handle number keys (both regular and numpad)
                      int? number;
                      int keyId = event.logicalKey.keyId;
                      if (keyId >= LogicalKeyboardKey.digit0.keyId && keyId <= LogicalKeyboardKey.digit9.keyId) {
                        number = keyId - LogicalKeyboardKey.digit0.keyId;
                      } else if (keyId >= LogicalKeyboardKey.numpad1.keyId && keyId <= LogicalKeyboardKey.numpad9.keyId) {
                        number = keyId - LogicalKeyboardKey.numpad0.keyId;
                      }

                      if (number != null && number >= 1 && number <= 9) {
                        _fillCell(number);
                        return KeyEventResult.handled;
                      }
                    }
                    return KeyEventResult.ignored;
                  },
                  child: _buildSudokuGrid())),

          // right panel: buttons and message box
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // buttons
                SizedBox(
                  width: 200,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _resetBoard,
                    child: const Text(
                      '全部清空',
                      style: TextStyle(fontSize: 32),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: 120,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _eraseCell,
                    child: const Text(
                      '擦除',
                      style: TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Number buttons 1-9
                ...List.generate(3, (row) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: List.generate(3, (col) {
                      int number = row * 3 + col + 1;
                      return Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: SizedBox(
                          width: 80,
                          height: 80,
                          child: ElevatedButton(
                            onPressed: () => _fillCell(number),
                            child: Text(
                              number.toString(),
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                }),

                // Message box to display keyboard events
                const SizedBox(height: 20),
                Container(
                  height: 0, // for debug, 0 = invisible
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.transparent),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      _keyboardEvents.join('\n'),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSudokuGrid() {
    return Container(
      margin: const EdgeInsets.all(5),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate the size of each cell based on available height
          final cellSize = (constraints.maxHeight - 20) / 9;

          return Column(
            children: List.generate(9, (row) {
              return Row(
                children: List.generate(9, (col) {
                  // Add blue border if the cell is selected
                  var cur_cell_selected = boardData.grid[row][col].isSelected;
                  Color borderColor = cur_cell_selected ? Colors.blue : Colors.black;
                  BorderSide top = BorderSide(color: borderColor, width: cur_cell_selected ? 3 : (row % 3 == 0 ? 3 : 1));
                  BorderSide bottom = BorderSide(color: borderColor, width: cur_cell_selected ? 3 : (row == 8 ? 3 : 1));
                  BorderSide left = BorderSide(color: borderColor, width: cur_cell_selected ? 3 : (col % 3 == 0 ? 3 : 1));
                  BorderSide right = BorderSide(color: borderColor, width: cur_cell_selected ? 3 : (col == 8 ? 3 : 1));

                  return GestureDetector(
                    onTap: () => _selectCell(row, col),
                    child: Container(
                      width: cellSize,
                      height: cellSize,
                      decoration: BoxDecoration(
                        // Set background color based on cell state
                        color: _getCellBackgroundColor(row, col),
                        border: Border(top: top, bottom: bottom, left: left, right: right),
                      ),
                      child: Center(
                        child: boardData.grid[row][col].hasValue
                            // If cell has a value, show it in a bigger font
                            ? Text(
                                boardData.grid[row][col].value.toString(),
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            // If cell is empty, show candidates in a 3x3 grid
                            : Builder(
                                builder: (context) {
                                  Set<int> uniqueCandidates = _getUniqueCandidates(row, col);
                                  return GridView.count(
                                    crossAxisCount: 3,
                                    children: List.generate(9, (index) {
                                      // Check if the candidate exists in the cell's candidates list
                                      bool hasCandidate = boardData.grid[row][col].candidates.contains(index + 1);
                                      // Check if this candidate is unique in its row, column, or box
                                      bool isUnique = uniqueCandidates.contains(index + 1);

                                      return Center(
                                        child: Text(
                                          hasCandidate ? (index + 1).toString() : '',
                                          style: TextStyle(
                                            fontSize: isUnique ? 24 : 16,
                                            fontWeight: FontWeight.normal,
                                            color: isUnique ? Colors.green : Colors.black,
                                          ),
                                        ),
                                      );
                                    }),
                                  );
                                },
                              ),
                      ),
                    ),
                  );
                }),
              );
            }),
          );
        },
      ),
    );
  }
}
