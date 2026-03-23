import 'dart:collection';

import '../data/campus_data.dart';

/// Finds the shortest path between [start] and [end] using BFS
/// (all edges are unweighted / equal cost).
///
/// Returns an ordered list of room names from start to end (inclusive).
/// Returns an empty list if no path exists.
List<String> findShortestPath(String start, String end) {
  if (start == end) return [start];
  if (!adjacencyGraph.containsKey(start) ||
      !adjacencyGraph.containsKey(end)) {
    return [];
  }

  final visited = <String>{start};
  final parent = <String, String>{};
  final queue = Queue<String>()..add(start);

  while (queue.isNotEmpty) {
    final current = queue.removeFirst();
    final neighbors = adjacencyGraph[current] ?? const <String>[];

    for (final neighbor in neighbors) {
      if (!adjacencyGraph.containsKey(neighbor)) {
        // Skip malformed references to missing nodes.
        continue;
      }
      if (visited.contains(neighbor)) continue;

      visited.add(neighbor);
      parent[neighbor] = current;

      if (neighbor == end) {
        final reversed = <String>[end];
        var node = end;
        while (parent.containsKey(node)) {
          node = parent[node]!;
          reversed.add(node);
          if (node == start) break;
        }
        return reversed.reversed.toList();
      }

      queue.add(neighbor);
    }
  }

  return [];
}
