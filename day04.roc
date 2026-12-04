import "data/day04.txt" as data : Str
example1 =
	\\rgbrgbrgbr
	\\?rv
	\\o??v???y
	\\??bg?v??
	\\??b?????
	\\???

example2 =
	\\rro??
	\\?g
	\\?g???
	\\??r?????
	\\??g?
	\\??
	\\yy?v?o
	\\???v
	\\b?g??
	\\?y??v?or
	\\????r?o
	\\??
	\\?????
	\\?r??v?r

part1 : Str -> Try(Str, _)
part1 = |input| {
	lines = input
		.trim()
		.split_on("\n")
		.map(
			|line| line
				.to_utf8()
				.map(
					|c| match c {
						'r' => Color(R)
						'o' => Color(O)
						'y' => Color(Y)
						'g' => Color(G)
						'b' => Color(B)
						'v' => Color(V)
						'?' => Wildcard
						_ => crash "invalid input"
					},
				),
		)

	var $sum = 0
	for line in lines {
		# dbg "------------"
		# dbg line
		# Try different pattern lengths
		for n in 1..=line.len() {
			var $pattern = line.sublist({ start: 0, len: n })
			var $ok = True
			for (i, next) in line.iter().with_index() {
				j = i % n
				prev = $pattern.get(j)?
				# dbg (prev, next)
				if prev == Wildcard {
					$pattern = $pattern.set(j, next)?
				} else if (next != Wildcard) and (prev != next) {
					$ok = False
					break
				}
			}
			if $ok {
				# dbg (n, $pattern)
				$sum = $sum + n
				break
			}
		}
	}
	Ok($sum.to_str())
}

part2 : Str -> Try(Str, _)
part2 = |input| {
	line = input
		.trim()
		.to_utf8()
		.drop_if(|c| c == '\n')
		.map(
			|c| match c {
				'r' => Color(R)
				'o' => Color(O)
				'y' => Color(Y)
				'g' => Color(G)
				'b' => Color(B)
				'v' => Color(V)
				'?' => Wildcard
				_ => crash "invalid input"
			},
		)

	dbg line

	var $sum = 0

	# Try different pattern lengths
	for n in 1..=line.len() {
		var $pattern = line.sublist({ start: 0, len: n })
		var $ok = True
		for (i, next) in line.iter().with_index() {
			j = i % n
			prev = $pattern.get(j)?
			# dbg (prev, next)
			if prev == Wildcard {
				$pattern = $pattern.set(j, next)?
			} else if (next != Wildcard) and (prev != next) {
				$ok = False
				break
			}
		}
		if $ok {
			# dbg (n, $pattern)
			$sum = $sum + n
			break
		}
	}
	Ok($sum.to_str())
}

main! = |_args| {
	expect part1(example1) == Ok("16")
	expect part2(example2) == Ok("16")

	p1 = part1(data)?
	p2 = part2(data)?

	expect p1 == "7920"
	expect p2 == "1912"

	echo!(p1)
	echo!("\n")
	echo!(p2)
	echo!("\n")

	Ok({})
}
