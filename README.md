# Campus Navigation

A Flutter-based indoor campus navigation mini project to find the shortest route between classrooms, labs, departments, and staircase connectors across three blocks/floors.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](#tech-stack)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](#tech-stack)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## Project Overview

Campus Navigation helps students quickly identify the best route from a source room to a destination room inside the college building map.

Core objectives:
- Model the campus as a graph (rooms as nodes, corridors/stairs as edges)
- Compute shortest routes using BFS
- Visualize routes clearly on an interactive map
- Provide step-by-step movement guidance for presentations and practical use

## Features

- Interactive zoom/pan campus map
- Source and destination room selection with searchable picker
- Shortest-path calculation using Breadth-First Search
- Staircase-aware multi-floor navigation
- Synchronized route-follow animation with guided camera movement
- Step-by-step route panel with markers
- Route legend and color coding for clarity

## Tech Stack

- Flutter (Material 3)
- Dart
- Graph-based pathfinding (BFS)

## Project Structure

- `lib/main.dart`: app entry and theme setup
- `lib/data/campus_data.dart`: room coordinates and adjacency graph
- `lib/logic/pathfinding.dart`: shortest-path algorithm
- `lib/screens/map_screen.dart`: main navigation screen and controls
- `lib/widgets/building_widget.dart`: room/stair node rendering
- `lib/painters/path_painter.dart`: graph and path drawing

## How It Works

1. User selects source and destination.
2. BFS finds the shortest path in an unweighted graph.
3. Path is highlighted with start/end markers.
4. Step panel shows ordered route instructions.

## SEO Description

Campus Navigation is a Flutter indoor navigation mini project by Karthikeyan S (karthi-ai-hub) that demonstrates graph-based shortest path finding (BFS), animated route guidance, and a multi-floor campus map UI for students and college projects.

## SEO Keywords

- campus navigation flutter
- flutter mini project
- indoor navigation app dart
- shortest path bfs flutter
- college campus route finder
- karthikeyan s
- karthi-ai-hub
- karthi nexgen tech

## Run Locally

```bash
flutter pub get
flutter run
```

## Analyze

```bash
flutter analyze
```

## Future Improvements

- Time-based route estimation
- Accessibility routes (ramps/lifts)
- Real-time location integration (BLE/Wi-Fi)
- Department-wise filtering and favorites
- Export/print route instructions

## Author

- Name: Karthikeyan S
- Brand: karthi-ai-hub
- Website: https://karthi-nexgen.tech

## Connect

- Portfolio: https://karthi-nexgen.tech
- GitHub profile: karthi-ai-hub
