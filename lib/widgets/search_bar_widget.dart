import 'package:flutter/material.dart';

class SearchBarWidget extends StatelessWidget {
  final Function(String)? onChanged;

  const SearchBarWidget({super.key,  this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      height: (MediaQuery.of(context).size.width * 0.13).clamp(46.0, 60.0),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: "Search flowers, gifts...",
                border: InputBorder.none,
                // suffixIcon: IconButton(
                //   icon: const Icon(Icons.close),
                //   onPressed: () {
                //     onChanged('');
                //   },
                // ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}