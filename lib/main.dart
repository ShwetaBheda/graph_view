import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:graphview/GraphView.dart';

void main() {
  runApp(const GraphDemoApp());
}

class GraphDemoApp extends StatelessWidget {
  const GraphDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: GraphFromJsonPage(),
    );
  }
}

class GraphFromJsonPage extends StatefulWidget {
  const GraphFromJsonPage({super.key});

  @override
  State<GraphFromJsonPage> createState() => _GraphFromJsonPageState();
}

class _GraphFromJsonPageState extends State<GraphFromJsonPage> {
  final Graph graph = Graph();
  final BuchheimWalkerConfiguration builder = BuchheimWalkerConfiguration();

  @override
  void initState() {
    super.initState();
    loadGraphData();
  }

  Future<void> loadGraphData() async {
    final String jsonString = await rootBundle.loadString('assets/graph.json');
    final List<dynamic> data = jsonDecode(jsonString);

    /// Map to keep unique nodes
    final Map<String, Node> nodes = {};

    for (var link in data) {
      final String left = link['left'];
      final String right = link['right'];

      /// Get or create nodes
      final Node leftNode = nodes.putIfAbsent(left, () => Node.Id(left));
      final Node rightNode = nodes.putIfAbsent(right, () => Node.Id(right));

      /// Add edge
      graph.addEdge(leftNode, rightNode);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    builder
      ..siblingSeparation = (30)
      ..levelSeparation = (50)
      ..subtreeSeparation = (30)
      ..orientation = BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM;

    return Scaffold(
      appBar: AppBar(title: const Text('GraphView Demo (from JSON)')),
      body: Center(
        child: InteractiveViewer(
          constrained: false,
          boundaryMargin: const EdgeInsets.all(100),
          minScale: 0.01,
          maxScale: 5.6,
          child: GraphView(
            graph: graph,
            algorithm: BuchheimWalkerAlgorithm(builder, TreeEdgeRenderer(builder)),
            builder: (Node node) {
              // node.key is the "id" we set with Node.Id(left/right)
              var id = node.key!.value;
              return nodeWidget(id);
            },
          ),
        ),
      ),
    );
  }

  Widget nodeWidget(String text) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        border: Border.all(color: Colors.blue, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
