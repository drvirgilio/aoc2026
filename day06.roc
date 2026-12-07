import "data/day06.txt" as data : Str
example =
	\\7-8
	\\6-9,8
	\\1-4,6
	\\5-7,6,2
	\\9-2,4
	\\3-1
	\\8-3

# parse input into a manual
parse : Str -> Try(List((U64, List(U64))), _)
parse = |input| input
	.trim()
	.split_on("\n")
	.map_try(
		|line| {
			fst = line.split_on("-").get(0)? |> U64.from_str()?
			snd = line.split_on("-").get(1)?.split_on(",").map_try(
				|str| {
					U64.from_str(str)
				},
			)?
			Ok((fst, snd))
		},
	)

Node : U64

# Returns a sorted list of directional edges
make_edges : List((U64, List(U64))) -> List((Node, Node))
make_edges = |manual| {
	var $graph = Set.empty()
	for (a, bs) in manual {
		for b in bs {
			# graph is bidirectional so include both directions
			$graph = $graph.insert((a, b))
			$graph = $graph.insert((b, a))
		}
	}
	$graph.to_list().sort_by(|(a, _)| a)
}

edges_to_graph : List((Node, Node)) -> Dict(Node, Set(Node))
edges_to_graph = |edges| {
	var $graph = Dict.empty()
	for (a, b) in edges {
		$graph = $graph.update(
			a,
			|prev| match prev {
				Ok(set_nodes) => Ok(set_nodes.insert(b))
				Err(Missing) => Ok(Set.single(b))
			},
		)
	}
	$graph
}

# count the edges coming from each node
count_edges : Dict(Node, Set(Node)) -> Dict(Node, U64)
count_edges = |graph| {
	var $counts : Dict(Node, U64)
	var $counts = Dict.empty()
	for (node, neighbors) in graph.iter() {
		$counts = $counts.insert(node, neighbors.len())
	}
	$counts
}

part1 : Str -> Try(Str, _)
part1 = |input| {
	manual = parse(input)?
	edges = make_edges(manual)

	graph : Dict(Node, Set(Node))
	graph = edges_to_graph(edges)

	counts : Dict(Node, U64)
	counts = count_edges(graph)

	dbg edges
	# dbg graph
	dbg counts

	# get corners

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
	# expect e2 == "-"
	# echo!(e2)
	# echo!("\n")

	# p2 = part2(data)?
	# expect p2 == "-"
	# echo!(p2)
	# echo!("\n")

	Ok({})
}
