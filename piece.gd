class_name Piece
extends Sprite2D  # <--- MUST be Sprite2D, not Node2D

# ---------------------------------------------------------
# DANGER ZONE: Do NOT put "var texture" here!
# The variable 'texture' already exists inside Sprite2D.
# ---------------------------------------------------------

enum Type { PAWN, ROOK, KNIGHT, BISHOP, QUEEN, KING }
enum PieceColor { WHITE, BLACK }

var type: Type
var piece_color: PieceColor

func setup(new_type: Type, new_color: PieceColor):
	type = new_type
	piece_color = new_color
	
	# 1. Color Code
	var color_code = "w" if piece_color == PieceColor.WHITE else "b"
	
	# 2. Type Code
	var type_code = ""
	match type:
		Type.PAWN:   type_code = "p"
		Type.ROOK:   type_code = "r"
		Type.KNIGHT: type_code = "h"
		Type.BISHOP: type_code = "b"
		Type.QUEEN:  type_code = "q"
		Type.KING:   type_code = "k"
	
	# 3. Path
	var path = "res://assets/%s%s.png" % [color_code, type_code]
	
	# 4. Loading
	# This 'texture' refers to the Sprite's image property
	texture = load(path)
