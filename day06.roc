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

	side_len : U64
	side_len = graph.len().to_f32().sqrt().floor_to_u64_try()?
	if (side_len * side_len != graph.len()) return Err(GraphLenNotSquare)
	if (side_len.is_even()) return Err(SideLenEven)

	corner : Node
	corner = counts
		.to_list()
		.find_first(|(_node, count)| count == 2)?.0

	var $top_row = [corner]
	for _ in 1..<side_len {
		visited : Set(Node)
		visited = Set.from_list($top_row)

		neighbors : Set(Node)
		neighbors = graph.get($top_row.last()?)?

		neighbors_unvisited : Set(Node)
		neighbors_unvisited = neighbors.difference(visited)
		# dbg neighbors_unvisited

		neighbors_unvisited_counts : Dict(Node, U64)
		neighbors_unvisited_counts = counts
			.to_list()
			.keep_if(|(node, _count)| neighbors_unvisited.contains(node))
			|> Dict.from_list

		next_node : Node
		next_node = neighbors_unvisited_counts.to_list().sort_by(|(_node, count)| count).first()?.0

		$top_row = $top_row.append(next_node)
	}
	top_row = $top_row

	var $grid : List(List(Node))
	var $grid = [top_row]
	for _ in 1..<side_len {
	    visited : Set(Node)
		visited = Set.from_list($grid.join())

		last = $grid.last()?
		thing = last.map_try(|node| {
    		neighbors : Set(Node)
    		neighbors = graph.get(node)?
            Ok(neighbors)
		})?

		dbg thing

		$grid = $grid.append(visited.to_list())
	}
	grid = $grid

	dbg grid

	# dbg edges
	# dbg graph
	# dbg counts

	# 	corners : List(Node)
	# 	corners = counts
	# 		.to_list()
	# 		.keep_if(|(_node, count)| count == 2)
	# 		.map(|(node, _count)| node)
	# 	if (corners.len() != 4) return Err(NumberCornersNotFour)
	#
	# 	var $top_row = [corners.get(0)?]
	# 	for n in 1..<side_len {
	#
	# 	}

	#
	# 	# frontier : Set(Node)
	# 	# visited : Dict(Node, (U64,U64))
	# 	# returns Try( Dict(Node,(U64,U64)), _ )
	# 	bfs : Set(Node), Dict(Node, (U64,U64)) -> Try(_,_) #Try(Dict(Node,(U64,U64)),_)
	# 	bfs = |frontier, visited| {
	# 		if (frontier.len() == 0) return Ok(visited)
	#
	# 		neighbors : Set(Node)
	# 		neighbors = frontier
	# 			.to_list()
	# 			.map_try(|node| graph.get(node)?.to_list() |> Ok())?
	# 			.join()
	# 			|> Set.from_list()
	#
	# 		visited_nodes : Set(Node)
	# 		visited_nodes = visited.to_list().map(|(node,_coord)| node) |> Set.from_list()
	#
	# 		# The set of nodes that haven't already been found
	# 		next_frontier : Set(U64)
	# 		next_frontier = neighbors.difference(visited_nodes)
	#
	# 		frontier_neighbors_visited : Set(Node)
	# 		frontier_neighbors_visited = neighbors.intersection(visited_nodes)
	#
	# 		# Dict(Node, Set(Node))
	# 		graph_frontier = graph.keep_if(|(node, _neighbors)| frontier.contains(node))
	# 		graph_frontier_to_visited = graph_frontier.map(|node, neighbors| {
	# 		    n_set = neighbors.keep_if(|neighbor| visited_nodes.contains(neighbor))
	# 			if (n_set.len() == 1)
	# 		})
	#
	#
	#
	#
	# 		dbg graph_frontier_to_visited
	#
	# 		# dbg visited
	# 		# dbg frontier
	# 		# dbg frontier_neighbors_visited
	# 		# # dbg neighbors
	# 		# dbg next_frontier
	#
	# 		Ok(visited)
	# 	}
	#
	# 	corner = corners.get(0)?
	# 	corner_neighbors = graph.get(corner)?
	#
	# 	corner_visited : Dict(Node, (U64, U64))
	# 	corner_visited = Dict.empty()
	# 		.insert(corner, (0, 0))
	# 		.insert(corner_neighbors.to_list().get(0)?, (0, 1))
	# 		.insert(corner_neighbors.to_list().get(1)?, (1, 0))
	#
	# 	# dbg corner
	# 	# dbg corner_neighbors
	# 	# dbg corner_visited
	#
	# 	thing = bfs(corner_neighbors, Dict.single(corner, (0,0)) )
	# 	# dbg thing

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
