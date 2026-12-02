import "data/day01.txt" as data : Str
example = "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76"

parse = |input| {
	input
		.trim()
		.split_on("\n")
		.map_try(U64.from_str)
}

count_dict = |xs| xs.fold(
	Dict.empty(),
	|dict, x| dict.update(
		x,
		|existing| match existing {
			Ok(count) => Ok(count + 1)
			Err(Missing) => Ok(1)
		},
	),
)

part1 : Str -> Str
part1 = |input| {
	nums = parse(input) ?? crash "invalid input"
	counts_dict = count_dict(nums)

	# Sort by most common to least common
	counts_sorted : List((U64, U64))
	counts_sorted = counts_dict.to_list().sort_by_reversed(
		|(_k, count)| {
			count
		},
	)

	# Get just the numbers without the counts
	nums_sorted = counts_sorted.map(
	    |(k,_)| k
	)

	# Get first 3 then multiply
	answer = nums_sorted.sublist({start: 0, len: 3}).fold(1,|prod,val| prod*val)
	answer.to_str()
}

part2 : Str -> Str
part2 = |input| {
    nums = parse(input) ?? crash "invalid input"
	sorted = nums.sort()
	counts_dict = count_dict(sorted)

	# Sort by least common to most common
	counts_sorted : List((U64, U64))
	counts_sorted = counts_dict.to_list().sort_by(
		|(_k, count)| {
			count
		},
	)

	# Get just the numbers without the counts
	nums_sorted = counts_sorted.map(
	    |(k,_)| k
	)

	# Get first 3 then multiply
	answer = nums_sorted.sublist({start: 0, len: 3}).fold(1,|prod,val| prod*val)
	answer.to_str()
}

main! = |_args| {
	e1 = part1(example)
	p1 = part1(data)
	e2 = part2(example)
	p2 = part2(data)

	expect e1 == "186276"
	expect p1 == "65837772"
	expect e2 == "193050"
	expect p2 == "49776384"

	echo!("part1\n")
	echo!("example: ")
	echo!(e1)
	echo!("\nanswer:  ")
	echo!(p1)
	echo!("\n\n")

	echo!("part2\n")
	echo!("example: ")
	echo!(e2)
	echo!("\nanswer:  ")
	echo!(p2)
	echo!("\n\n")

	Ok({})
}
