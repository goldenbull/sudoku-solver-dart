import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../widgets/custom_app_bar.dart';
import '../models/board_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Initialize a BoardData object with a predefined grid
  late BoardData boardData;

  @override
  void initState() {
    super.initState();
    boardData = BoardData([
      [5, 3, null, null, 7, null, null, null, null],
      [6, null, null, 1, 9, 5, null, null, null],
      [null, 9, 8, null, null, null, null, 6, null],
      [8, null, null, null, 6, null, null, null, 3],
      [4, null, null, 8, null, 3, null, null, 1],
      [7, null, null, null, 2, null, null, null, 6],
      [null, 6, null, null, null, null, 2, 8, null],
      [null, null, null, 4, 1, 9, null, null, 5],
      [null, null, null, null, 8, null, null, 7, 9],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 标题
      appBar: CustomAppBar(title: '数独助手'),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const SizedBox(height: 20),
            _buildSudokuGrid(),
            const SizedBox(height: 30),
            const Text(
              'Platform Info:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              kIsWeb ? 'Running on Web' : 'Running on Mobile',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSudokuGrid() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Column(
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

              return Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  border: Border(
                      top: top, bottom: bottom, left: left, right: right),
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
              );
            }),
          );
        }),
      ),
    );
  }
}
