extends Sprite2D

const BOARD_SIZE = 8
const CELL_WIDTH = 18
const TEXTURE_HOLDER = preload("res://scenes/texture_holder.tscn")
#black pieces
const BB = preload("res://assests/bb.tres")
const BH = preload("res://assests/bh.tres")
const BK = preload("res://assests/bk.tres")
const BP = preload("res://assests/bp.tres")
const BQ = preload("res://assests/bq.tres")
const BR = preload("res://assests/br.tres")

#white pieces
const WB = preload("res://assests/wb.tres")
const WH = preload("res://assests/wh.tres")
const WK = preload("res://assests/wk.tres")
const WP = preload("res://assests/wp.tres")
const WQ = preload("res://assests/wq.tres")
const WR = preload("res://assests/wr.tres")

#turn constants
const WHITES_TURN = preload("res://assests/whites_turn.png")
const BLACKS_TURN = preload("res://assests/blacks_turn.png")
const PIECE_MOVE = preload("res://assests/Piece_move.png")

#references
@onready var pieces: Node2D = $Pieces
@onready var dots: Node2D = $Dots
@onready var turn: Sprite2D = $Turn


#variables
var board : Array 
var white : bool = true #confirms turn
var state : bool = false #confirms move
var moves = []
var selected_piece : Vector2

# piece index
#-1 = black pawn
#-2 = black knight
# - 3 = black bishop
# - 4 = black rook
# -5 = black queen
#- 6 = black king
# 1 = white pawn
# 2 = white knight
#  3 = white bishop
#  4 = white rook
# 5 = white queen
# 6 = white king

func _ready():
	board = []
	board.append([4, 2, 3, 5, 6, 3, 2, 4])
	board.append([1, 1, 1, 1, 1, 1, 1, 1])
	board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([0, 0, 0, 0, 0, 0, 0, 0])
	board.append([-1, -1, -1, -1, -1, -1, -1, -1])
	board.append([-4, -2, -3, -5, -6, -3, -2, -4])
	
	display_board()

func _input(event):
	if event is InputEventMouseButton && event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if is_mouse_out(): return 
			var var1 = snapped(get_global_mouse_position().x , 0)/ CELL_WIDTH
			var var2 = snapped(-get_global_mouse_position().y , 0)/ CELL_WIDTH
			
			#first click to show moves depending on white or black
			if !state && (white && board[var2][var1] > 0 || !white && board[var2][var1] < 0):
				selected_piece = Vector2(var2, var1)
				show_options()
				
				state = true
			#second click after state is true to confirm move
			elif state: set_move(var2, var1)
				
			

func show_options():
	moves = get_moves()
	if moves == []:
		state = false
		return
	show_dots()


func show_dots():
	for i in moves:
		var holder = TEXTURE_HOLDER.instantiate()
		dots.add_child(holder)
		holder.texture = PIECE_MOVE
		holder.global_position = Vector2((i.y * CELL_WIDTH + CELL_WIDTH/2), (-i.x * CELL_WIDTH - CELL_WIDTH/2))

func delete_dots():
	for child in dots.get_children():
		child.queue_free()

func set_move(var2, var1):
	for i in moves: 
		if i.x == var2 && i.y == var1:
			board[var2][var1] = board[selected_piece.x][selected_piece.y]
			board[selected_piece.x][selected_piece.y] = 0
			white = !white
			display_board()
			break
	delete_dots()
	state = false


func get_moves():
	var _moves = []
	match abs(board[selected_piece.x][selected_piece.y]):
		1:_moves = get_pawn_moves()
		2:_moves = get_knight_moves()
		3:_moves = get_bishop_moves()
		4:_moves = get_rook_moves()
		5:_moves = get_queen_moves()
		6:_moves = get_king_moves()
	return _moves

#moves for each pieces

func get_rook_moves():
	var _moves = []
	var directions = [Vector2(0,1), Vector2(0,-1), Vector2(1,0), Vector2(-1,0)]
	
	for i in directions:
		var pos = selected_piece
		pos +=i
		while is_valid_position(pos):
			if is_empty(pos): _moves.append(pos)
			elif is_enemy(pos): 
				_moves.append(pos)
				break
			else: break
			pos +=i
	
	return _moves

func get_bishop_moves():
	var _moves = []
	var directions = [Vector2(1,1), Vector2(1,-1), Vector2(-1,1), Vector2(-1,-1)]
	
	for i in directions:
		var pos = selected_piece
		pos +=i
		while is_valid_position(pos):
			if is_empty(pos): _moves.append(pos)
			elif is_enemy(pos): 
				_moves.append(pos)
				break
			else: break
			pos +=i
	
	return _moves

func get_queen_moves():
	var _moves = []
	var directions = [Vector2(1,1), Vector2(1,-1), Vector2(-1,1), Vector2(-1,-1), Vector2(0,1), Vector2(0,-1), Vector2(1,0), Vector2(-1,0)]
	
	for i in directions:
		var pos = selected_piece
		pos +=i
		while is_valid_position(pos):
			if is_empty(pos): _moves.append(pos)
			elif is_enemy(pos): 
				_moves.append(pos)
				break
			else: break
			pos +=i
	
	return _moves

func get_king_moves():
	var _moves = []
	var directions = [Vector2(1,1), Vector2(1,-1), Vector2(-1,1), Vector2(-1,-1), Vector2(0,1), Vector2(0,-1), Vector2(1,0), Vector2(-1,0)]
	
	for i in directions:
		var pos = selected_piece + i
		if is_valid_position(pos):
			if is_empty(pos): _moves.append(pos)
			elif is_enemy(pos): 
				_moves.append(pos)
	return _moves

func get_knight_moves():
	var _moves = []
	var directions = [Vector2(2,1), Vector2(2,-1), Vector2(-2,1), Vector2(-2,-1), Vector2(1,2), Vector2(1,-2), Vector2(-1,2), Vector2(-1,-2)]
	
	for i in directions:
		var pos = selected_piece + i
		if is_valid_position(pos):
			if is_empty(pos): _moves.append(pos)
			elif is_enemy(pos): 
				_moves.append(pos)
	return _moves

func get_pawn_moves():
	var _moves = []
	var direction 
	var is_first_move = false
	
	if white: direction = Vector2(1,0)
	else: direction = Vector2(-1,0)
	
	if white && selected_piece.x == 1 || !white && selected_piece.x == 6 : is_first_move = true
	
	
	var pos  = selected_piece + direction 
	if is_empty(pos): _moves.append(pos)
	
	pos = selected_piece + Vector2(direction.x , 1)
	if is_valid_position(pos):
		if is_enemy(pos): _moves.append(pos)
	
	pos = selected_piece + Vector2(direction.x , -1)
	if is_valid_position(pos):
		if is_enemy(pos): _moves.append(pos)
	
	pos = selected_piece + direction*2
	if is_first_move && is_empty(pos) && is_empty(selected_piece+ direction ): _moves.append(pos)
	
	return _moves

func is_valid_position(pos : Vector2):
	if pos.x >= 0 && pos.x <BOARD_SIZE && pos.y >= 0 && pos.y < BOARD_SIZE: return true
	return false


func is_empty(pos: Vector2):
	if board[pos.x][pos.y] == 0 : return true
	return false


func is_enemy(pos: Vector2):
	if white && board[pos.x][pos.y] < 0 || !white && board[pos.x][pos.y]>0 : return true
	return false

func is_mouse_out():
	if get_global_mouse_position().x < 0 || get_global_mouse_position().x > 144 ||get_global_mouse_position().y > 0 || get_global_mouse_position().y < -144 : 
			return true
	return false

func display_board():
	for child in pieces.get_children():
		child.queue_free()
		
		
	for i in BOARD_SIZE:
		for j in BOARD_SIZE:
			var holder = TEXTURE_HOLDER.instantiate()
			pieces.add_child(holder)
			holder.position = Vector2((j * CELL_WIDTH + CELL_WIDTH/2)-72, (-i * CELL_WIDTH - CELL_WIDTH/2)+ 72)
			#to correctly fix the pieces onto the board we did - 72 and +72 might interefer with moving
			
			match board[i][j]:
				-6 : holder.texture = BK
				-5 : holder.texture = BQ
				-4 : holder.texture = BR
				-3 : holder.texture = BB
				-2 : holder.texture = BH
				-1 : holder.texture = BP
				0: holder.texture = null
				6 : holder.texture = WK
				5 : holder.texture = WQ
				4 : holder.texture = WR
				3 : holder.texture = WB
				2 : holder.texture = WH
				1 : holder.texture = WP
			# fixing piece sizes
			if holder.texture != null:
				var texture_size = holder.texture.get_size()
				# Calculate the scale factor to fit the texture into the cell_width
				var scale_factor_x = float(CELL_WIDTH) / texture_size.x
				var scale_factor_y = float(CELL_WIDTH) / texture_size.y
				# using small scale to make it fit
				var final_scale = min(scale_factor_x, scale_factor_y)
				holder.scale = Vector2(final_scale, final_scale)
				
	if white: turn.texture = WHITES_TURN
	else: turn.texture = BLACKS_TURN
