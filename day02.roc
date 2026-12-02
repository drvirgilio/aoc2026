import "data/day02.txt" as data : List(U8)

example : List(U8)
example = ("obbvb").to_utf8()

char_to_num : U8 -> I64
char_to_num = |c| match c {
       'r' => 0
        'o' => 1
        'y' => 2
        'g' => 3
        'b' => 4
        'v' => 5
        _ => crash "invalid input"
}

distance : U8, U8 -> I64
distance = |a, b| {
    n = char_to_num(a)
    m = char_to_num(b)
    (m-n-1).mod_by(6)+1
}

part1 = |input| {
    var $prev = 'r'
    var $sum = 0
    for next in input {
        $sum = $sum + distance($prev, next)
        $prev = next
    }
    $sum.to_str()
}

example2 : List(U8)
example2 = "rybryb".to_utf8()

part2 = |input| {
    count_eq = |xs, x| {xs.fold(0, |sum, c| {if (c == x) {sum + 1} else {sum}})}

    counts : List(U64)
    counts = "rvbgyo".to_utf8().map(|c| {count_eq(input,c)})

    var $sum = 0
    var $dist = 6
    for count in counts {
        if count == 0 {
            $dist = $dist - 1
        } else {
            $sum = $sum + 6*(count-1) + $dist
            $dist = 5
        }
    }
    $sum.to_str()
}

main! = |_args| {
    e1 = part1(example)
	p1 = part1(data)
	e2 = part2(example2)
	p2 = part2(data)

	expect e1 == "16"
	expect p1 == "3225"
	expect e2 == "32"
	expect p2 == "5455"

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
