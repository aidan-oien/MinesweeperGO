extends Node

enum {
	EASY,
	INTERMEDIATE,
	EXPERT
}

const DIFFICULTY_COLOR : Dictionary = {
	EASY: Color("00ff00"),
	INTERMEDIATE: Color("ff9600"),
	EXPERT: Color("ff0000")
}

const DIFFICULTY_BOARD_SIZE : Dictionary = {
	EASY: Vector3(9,9,10),
	INTERMEDIATE: Vector3(16,16,40),
	EXPERT: Vector3(16,30,99)
}

var MINESWEEPER_DIFFICULTY : int = 0
var MINESWEEPER_BOARD_NAME : String = ""
var MINESWEEPER_RESULT_TIME : int = 0
