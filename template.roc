import "data/dayXX.txt" as data : Str
example = ""

part1 : Str -> Try(Str, _)
part1 = |input| {
	Ok("-")
}

part2 : Str -> Try(Str, _)
part2 = |input| {
	Ok("-")
}

main! = |_args| {
	e1 = part1(example)?
	expect e1 == "-"
	echo!(e1)
	echo!("\n")

	# p1 = part1(data)?
	# expect p1 == "-"
	# echo!(p1)
	# echo!("\n")

	# e2 = part2(example)?
	# expect e2 == Ok("-")
	# echo!(e2)
	# echo!("\n")

	# p2 = part2(data)?
	# expect p2 == "-"
	# echo!(p2)
	# echo!("\n")

	Ok({})
}
