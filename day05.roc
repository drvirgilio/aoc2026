data = "[/3] [*5] [*8] [bksp] [9] [1->9] [2] [oct] [0->3]"

example = "[9] [*9] [/2] [1->9] [oct] [bksp]"

octal = |base10| {
	f = |dividend, result, place| {
		if (dividend == 0) result
		else {
			quotient = dividend // 8
			remainder = dividend % 8
			f(quotient, result + remainder * place, place * 10)
		}
	}
	f(base10, 0, 1)
}

# In the number n, replace all digits a with the digit b
replace : U64, U64, U64 -> U64
replace = |n, a, b| {
	if (n == 0 and a != 0) 0
	else if (n == 0 and a == 0) b
	else {
		q = n // 10
		r1 = n % 10 # digit in ones place
		r2 = if (r1 != a) r1 else b # new ones place digit
		if (n > 9)
			10 * replace(q, a, b) + r2
		else
			r2
	}
}

Operation : [Divide(U8), Enter(U8), Multiply(U8), Replace(U8, U8), Octal, Backspace]

op_to_str : Operation -> Str
op_to_str = |op| match op {
	Backspace => "[bksp]"
	Octal => "[oct]"
	Multiply(a) => "[*${a.to_str()}]"
	Divide(a) => "[/${a.to_str()}]"
	Replace(a, b) => "[${a.to_str()}->${b.to_str()}]"
	Enter(a) => "[${a.to_str()}]"
}

parse : Str -> Try(List(Operation), _)
parse = |input| {
	input.trim().split_on(" ").map_try(
		|s| match s {
			# Note: these match terms must be in specific order to parse correctly
			"[bksp]" => Ok(Backspace)
			"[oct]" => Ok(Octal)
			"[*${a}]" => Ok(Multiply(U8.from_str(a)?))
			"[/${a}]" => Ok(Divide(U8.from_str(a)?))
			"[${a}->${b}]" => Ok(Replace(U8.from_str(a)?, U8.from_str(b)?))
			"[${a}]" => Ok(Enter(U8.from_str(a)?))
			_ => Err(UnknownOperation)
		},
	)
}

operate : U64, Operation -> U64
operate = |n, op| {
	result = match op {
		Enter(digit) => n * 10 + digit.to_u64()
		Multiply(digit) => n * digit.to_u64()
		Divide(digit) => n // digit.to_u64()
		Replace(a, b) => replace(n, a.to_u64(), b.to_u64())
		Octal => octal(n)
		Backspace => n // 10
	}
	# An operation does nothing if the result is over 4 digits long
	if (result <= 9999) result else n
}

expect operate(0, Enter(6)) == 6
expect operate(0, Multiply(6)) == 0
expect operate(0, Divide(6)) == 0
expect operate(0, Replace(0, 6)) == 6
expect operate(0, Replace(1, 6)) == 0
expect operate(0, Enter(6)) == 6

expect operate(123, Enter(4)) == 1234
expect operate(11, Multiply(9)) == 99
expect operate(15, Divide(2)) == 7
expect operate(16, Divide(2)) == 8
expect operate(531, Replace(3, 8)) == 581
expect operate(531, Replace(4, 8)) == 531
expect operate(10, Replace(0, 3)) == 13
expect operate(123, Octal) == 173
expect operate(173, Octal) == 255
expect operate(123, Backspace) == 12

reachable : List(Operation), [Finite(U64), Infinite] -> Set(U64)
reachable = |operations, max_level| {
	bfs : Set(U64), Set(U64), [Finite(U64), Infinite] -> Set(U64)
	bfs = |frontier, visited, remaining_steps| {
		# dbg visited.to_list().sort()
		# dbg frontier.to_list().sort()

		if (remaining_steps == Finite(0) or frontier.is_empty()) return visited

		# Calculate the set of numbers that can be reached from the current frontier using one operation
		neighbors : List(U64)
		neighbors = frontier.to_list().sort().join_map(
			|current| {
				operations.map(
					|op| {
						result = operate(current, op)
						# dbg "${current.to_str()} ${op_to_str(op)} ${result.to_str()}"
						result
					},
				)
			},
		)

		# The set of numbers that haven't already been found
		next_frontier : Set(U64)
		next_frontier = Set.from_list(neighbors).difference(visited)

		new_remaining_steps = match remaining_steps {
			Finite(a) => Finite(a - 1)
			Infinite => Infinite
		}
		bfs(next_frontier, visited.union(next_frontier), new_remaining_steps)
	}

	initial = Set.single(0)
	bfs(initial, initial, max_level)
}

part1 : Str -> Try(Str, _)
part1 = |input| {
	ops = parse(input)?
	nums = reachable(ops, Finite(3))
	sum = nums.iter().sum()
	Ok(sum.to_str())
}

part2 : Str -> Try(Str, _)
part2 = |input| {
	ops = parse(input)?
	nums = reachable(ops, Infinite)
	sum = nums.iter().sum()
	Ok(sum.to_str())
}

main! = |_args| {
	e1 = part1(example)?
	expect e1 == "4268"
	# echo!(e1)
	# echo!("\n")

	p1 = part1(data)?
	expect p1 == "17676"
	echo!(p1)
	echo!("\n")

	e2 = part2(example)?
	expect e2 == "35332647"
	# echo!(e2)
	# echo!("\n")

	p2 = part2(data)?
	expect p2 == "40180768"
	echo!(p2)
	echo!("\n")

	Ok({})
}
