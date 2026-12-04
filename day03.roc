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

# Grids must have at least 1 cell and rows are all same width
# Use verify() to ensure these properties are true
Grid := { list : List(List(Bool)) }.{
	# Iterates through coordinates
	iter : Grid -> Iter((U64, U64))
	iter = |grid| Iter.custom(
		(0, 0),
		Err(Unknown),
		|(x, y)| {
			if y >= grid.height() {
				Err(NoMore)
			} else {
				if x + 1 >= grid.width() {
					Ok(((x, y), (0, y + 1)))
				} else {
					Ok(((x, y), (x + 1, y)))
				}
			}
		},
	)

	parse : Str -> Try(Grid, _)
	parse = |input| {
		try_value : Try(List(List(Bool)), _)
		try_value = input
			.trim()
			.split_on("\n")
			.map_try(
				|s| s.to_utf8().map_try(
					|c| {
						if (c == '.') Ok(False)
						else if (c == '#') Ok(True)
						else Err(UnrecognizedCharacter)
					},
				),
			)

		# Ok({ list : try_value? })
		match try_value {
			Ok(ok) => Ok({ list: ok })
			Err(err) => Err(err)
		}
	}

	verify : Grid -> Try({}, _)
	verify = |grid| {
		first = grid.list.first() ?? return Err(GridHeightZero)
		w = first.len()

		if (w == 0) return Err(GridWidthZero)

		# verify row lengths
		for row in grid.list {
			if (row.len() != w) return Err(GridWidthMismatch)
		}

		Ok({})
	}

	# only call after grid has been verified
	width : Grid -> U64
	width = |grid| {
		row = grid.list.first() ?? crash "Invalid Grid"
		row.len()
	}

	# only call after grid has been verified
	height : Grid -> U64
	height = |grid| grid.list.len()

	cell : Grid, U64, U64 -> Try(Bool, [OutOfBounds])
	cell = |grid, x, y| {
		row = grid.list.get(y)?
		row.get(x)
	}
}

part1 : Str -> Try(Str, _)
part1 = |input| {
	grid : Grid
	grid = Grid.parse(input)?
	grid.verify()?

	var $count : U64
	var $count = 0

	for (x, y) in grid {
		# dbg "${x.to_str()}, ${y.to_str()}"
		dx_max = grid.width() - 1 - x
		dy_max = grid.height() - 1 - y
		d_max = dx_max.min(dy_max)
		for d in 1..=d_max {
			nw = grid.cell(x, y)?
			ne = grid.cell(x + d, y)?
			sw = grid.cell(x, y + d)?
			se = grid.cell(x + d, y + d)?
			if nw and ne and sw and se {
				$count = $count + 1
				# dbg "square d=${d.to_str()}"
			}
		}
	}
	# dbg "-----"

	Ok($count.to_str())
}

part2 : Str -> Try(Str, _)
part2 = |input| {
	grid : Grid
	grid = Grid.parse(input)?
	grid.verify()?

	var $count : U64
	var $count = 0

	for (x, y) in grid {
		# dbg "${x.to_str()}, ${y.to_str()}"
		# r,l,d for left,right,down offsets
		r_max = grid.width() - 1 - x
		l_max = x
		d_max = grid.height() - 1 - y

		for r in 1..=r_max {
			for l in 0..=l_max {
				d = r + l
				if d <= d_max {
					c1 = grid.cell(x, y)?
					c2 = grid.cell(x + r, y + l)?
					c3 = grid.cell(x - l, y + r)?
					c4 = grid.cell(x + r - l, y + d)?

					if c1 and c2 and c3 and c4 {
						$count = $count + 1
					}
				}
			}
		}
	}
	# dbg "-----"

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
