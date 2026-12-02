import "data.txt" as data : Str

example : Str
example =
	\\57
	\\57
	\\55
	\\57
	\\76
	\\78
	\\57
	\\45
	\\43
	\\78
	\\43
	\\76
	\\43
	\\78
	\\57
	\\45
	\\57
	\\76
	\\43
	\\43
	\\76

part1 : Str -> Str
part1 = |input| {
	lines = input.split_on("\n")
	nums = lines.map(
		|s| {
			U64.from_str(s) ?? 0
		},
	)
	sorted = nums.sort()

	var $counts : Dict(U64, U64)
	var $counts = Dict.empty()
	for n in sorted {
		$counts = $counts.update(
			n,
			|existing| match existing {
				Ok(count) => Ok(count + 1)
				Err(Missing) => Ok(1)
			},
		)
	}

	counts_sorted : List((U64, U64))
	counts_sorted = $counts.to_list().sort_by_reversed(
		|(_k, count)| {
			count
		},
	)

	var $product = 1
	for i in 0..<3 {
		num = (counts_sorted.get(i) ?? (0, 0)).0
		$product = $product * num
	}

	$product.to_str()
}

part2 : Str -> Str
part2 = |input| {
	lines = input.split_on("\n")
	nums = lines.map(
		|s| {
			U64.from_str(s) ?? 0
		},
	)
	sorted = nums.sort()

	var $counts : Dict(U64, U64)
	var $counts = Dict.empty()
	for n in sorted {
		$counts = $counts.update(
			n,
			|existing| match existing {
				Ok(count) => Ok(count + 1)
				Err(Missing) => Ok(1)
			},
		)
	}

	counts_sorted : List((U64, U64))
	counts_sorted = $counts.to_list().sort_by(
		|(_k, count)| {
			count
		},
	)

	var $product = 1
	for i in 0..<3 {
		num = (counts_sorted.get(i) ?? (0, 0)).0
		$product = $product * num
	}

	$product.to_str()
}

main! = |_args| {
	echo!("part1\n")
	echo!("example: ")
	echo!(part1(example))
	echo!("\nanswer:  ")
	echo!(part1(data))
	echo!("\n\n")

	echo!("part2\n")
	echo!("example: ")
	echo!(part2(example))
	echo!("\nanswer:  ")
	echo!(part2(data))
	echo!("\n\n")

	Ok({})
}
