import 'package:flutter/material.dart';

class APageHeading extends StatelessWidget {
  const APageHeading({
    super.key,
    required this.heading,
    this.rightSideWidget,
  });

  final String heading;
  final Widget? rightSideWidget;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            heading,
            style: Theme.of(context).textTheme.headlineLarge,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (rightSideWidget != null) rightSideWidget!,
      ],
    );
  }
}
