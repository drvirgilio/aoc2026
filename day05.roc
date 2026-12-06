data = "[/3] [*5] [*8] [bksp] [9] [1->9] [2] [oct] [0->3]"

example = "[9] [*9] [/2] [1->9] [oct] [bksp]"

part1 : Str -> Try(Str, _)
part1 = |input| {
	ops = input.trim().split_on(" ").map_try(
		|s_brackets| {
			s = s_brackets.drop_prefix("[").drop_suffix("]")
			if (s == "bksp") Ok(Back)
			else if (s == "oct") Ok(Octal)
			else if s.starts_with("/") {
				num = s.drop_prefix("/") |> U64.from_str
				Ok(Divide(num?))
			} else if s.starts_with("*") {
				num = s.drop_prefix("*") |> U64.from_str
				Ok(Multiply(num?))
			} else if s.contains("->") {
				fst = U64.from_str_prefix(s)?
				a = fst.value
				b = fst.rest.drop_prefix("->") |> U64.from_str()?
				Ok(Replace(a, b))
			} else {
				num = U64.from_str(s)?
				Ok(Enter(num))
			}
		},
	)
	dbg ops

	operate : U64, [Divide(U64), Enter(U64), Multiply(U64), Replace(U64, U64), Octal, Back] -> Try(U64, _)
	operate = |n, op| {
		n_str = n.to_str()
		n_list = n.to_str().to_utf8()
		res : U64
		res = match op {
			Enter(num) => {
				c : U8
				c = num.to_str().to_utf8().first()?
				n_list.append(c) |> Str.from_utf8_lossy |> U64.from_str()?
			}
			Multiply(num) => {
				n * num
			}
			Divide(num) => {
				n / num
			}
			Replace(a, b) => {
				a_str = a.to_str()
				b_str = b.to_str()
				n_str.replace_each(a_str, b_str) |> U64.from_str()?
			}
			Octal => {
				999
			}
			Back => {
				n_list.drop_last(1) |> Str.from_utf8_lossy |> U64.from_str()?
			}
		}
		Ok(res)
	}

	expect operate(531, Replace(3, 8)) == Ok(581)
	dbg operate(531, Replace(3, 8))

	Ok("-")
}

part2 : Str -> Try(Str, _)
part2 = |_input| {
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
