import "data/day03.txt" as data : Str
example1 =
	\\#.###
	\\.##.#
	\\##.##
	\\.#.#.
	\\.##.#

example5 =
	\\#.#.#
	\\.....
	\\#.#.#
	\\.....
	\\#.#.#

example30 =
	\\#####
	\\#####
	\\#####
	\\#####
	\\#####

example196 =
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######
	\\#######

part1 = |input| {
	grid : List(List(Bool))
	grid = input
		.trim()
		.split_on("\n")
		.map(
			|s| {
				s.to_utf8().map(
					|c| {
						if (c == '.') False
						else if (c == '#') True
						else crash "unrecognized character"
					},
				)
			},
		)

	height = grid.len()
	width = (grid.get(0)?).len()

	var $count : U64
	var $count = 0

	# n,e,s,w is for cardinal directions
	for (y, row_n) in grid.iter().with_index() {
		# dbg row_n
		for (x, cell_nw) in row_n.iter().with_index() {
			var $offset = 0
			while True {
				$offset = $offset + 1
				too_wide = x + $offset >= width
				too_high = y + $offset >= height
				if (too_wide or too_high) break
				cell_ne = row_n.get(x + $offset) ?? crash "cell_ne get failure"
				row_s = grid.get(y + $offset) ?? crash "row_s get failure"
				cell_sw = row_s.get(x) ?? crash "cell_sw get failure"
				cell_se = row_s.get(x + $offset) ?? crash "cell_se get failure"

				if cell_nw and cell_ne and cell_sw and cell_se {
					#    dbg y
					#    dbg x
					# dbg $offset
					#    dbg "-----------"
					$count = $count + 1
				}
			}
		}
	}

	Ok($count.to_str())
}

part2 = |input| {
	grid : List(List(Bool))
	grid = input
		.trim()
		.split_on("\n")
		.map(
			|s| {
				s.to_utf8().map(
					|c| {
						if (c == '.') False
						else if (c == '#') True
						else crash "unrecognized character"
					},
				)
			},
		)

	height = grid.len()
	width = (grid.get(0)?).len()

	# verify row lengths
	for row in grid {
		if (row.len() != width) return Err(WidthMismatch)
	}

	var $count : U64
	var $count = 0

	# n,e,s,w is for cardinal directions
	for (y, row_n) in grid.iter().with_index() {
		# dbg row_n
		for (x, cell_1) in row_n.iter().with_index() {
			# r,l,d for left,right,down offsets
			r_max = width - 1 - x
			l_max = x
			d_max = height - 1 - y

			for r in 1..=r_max {
				for l in 0..=l_max {
					d = r + l
					if d <= d_max {
						# coord_1 = (x,y)
						coord_2 = (x + r, y + l)
						coord_3 = (x - l, y + r)
						coord_4 = (x + r - l, y + d)

						get_cell : List(List(a)), (U64, U64) -> a
						get_cell = |g, coord| {
							row = g.get(coord.1) ?? crash "bad row"
							cell = row.get(coord.0) ?? crash "bad col"
							cell
						}

						# cell_1 = get_cell(coord_1)
						cell_2 = get_cell(grid, coord_2)
						cell_3 = get_cell(grid, coord_3)
						cell_4 = get_cell(grid, coord_4)

						if cell_1 and cell_2 and cell_3 and cell_4 {
							$count = $count + 1
						}
					}
				}
			}
		}
	}

	Ok($count.to_str())
}

main! = |_args| {
	expect part1(example1) == Ok("1")
	expect part1(example5) == Ok("5")
	expect part1(example30) == Ok("30")
	expect part2(example196) == Ok("196")

	p1 = part1(data)?
	p2 = part2(data)?

	expect p1 == "322"
	expect p2 == "1281"

	echo!(p1)
	echo!("\n")
	echo!(p2)
	echo!("\n")

	Ok({})
}
