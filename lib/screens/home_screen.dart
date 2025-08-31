import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../widgets/custom_app_bar.dart';
import '../models/board_data.dart';
import '../models/cell.dart';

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

  @override
  void initState() {
    super.initState();
    boardData = BoardData.empty();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 标题
      appBar: CustomAppBar(title: '数独助手'),
      body: Row(
        children: <Widget>[
          Expanded(
            child: _buildSudokuGrid(),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _resetBoard,
              child: const Text('Reset'),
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
                  // Determine border thickness for Sudoku grid lines
                  BorderSide top = BorderSide(
                      color: row % 3 == 0 ? Colors.black : Colors.grey,
                      width: row % 3 == 0 ? 3 : 1);
                  BorderSide bottom =
                      BorderSide(color: Colors.black, width: row == 8 ? 3 : 1);
                  BorderSide left = BorderSide(
                      color: col % 3 == 0 ? Colors.black : Colors.grey,
                      width: col % 3 == 0 ? 3 : 1);
                  BorderSide right =
                      BorderSide(color: Colors.black, width: col == 8 ? 3 : 1);

                  // Add blue border if the cell is selected
                  Color borderColor = boardData.grid[row][col].isSelected 
                    ? Colors.blue 
                    : Colors.black;
                    
                  BorderSide selectedTop = BorderSide(
                      color: boardData.grid[row][col].isSelected 
                        ? Colors.blue 
                        : (row % 3 == 0 ? Colors.black : Colors.grey),
                      width: boardData.grid[row][col].isSelected 
                        ? 3 
                        : (row % 3 == 0 ? 3 : 1));
                        
                  BorderSide selectedBottom = BorderSide(
                      color: boardData.grid[row][col].isSelected 
                        ? Colors.blue 
                        : Colors.black,
                      width: boardData.grid[row][col].isSelected 
                        ? 3 
                        : (row == 8 ? 3 : 1));
                        
                  BorderSide selectedLeft = BorderSide(
                      color: boardData.grid[row][col].isSelected 
                        ? Colors.blue 
                        : (col % 3 == 0 ? Colors.black : Colors.grey),
                      width: boardData.grid[row][col].isSelected 
                        ? 3 
                        : (col % 3 == 0 ? 3 : 1));
                        
                  BorderSide selectedRight = BorderSide(
                      color: boardData.grid[row][col].isSelected 
                        ? Colors.blue 
                        : Colors.black,
                      width: boardData.grid[row][col].isSelected 
                        ? 3 
                        : (col == 8 ? 3 : 1));

                  return GestureDetector(
                    onTap: () => _selectCell(row, col),
                    child: Container(
                      width: cellSize,
                      height: cellSize,
                      decoration: BoxDecoration(
                        border: Border(
                            top: selectedTop, 
                            bottom: selectedBottom, 
                            left: selectedLeft, 
                            right: selectedRight),
                      ),
                      child: Center(
                        child: Text(
                          boardData.grid[row][col].isEmpty
                              ? ''
                              : boardData.grid[row][col].value.toString(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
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
