// import 'package:flutter/material.dart';
//
// /// Wraps a minigame screen so its designed layout scales down gracefully on
// /// smaller Android devices instead of overflowing the viewport. When there is
// /// enough space, the child keeps its original size.
// class MinigameResponsiveFrame extends StatelessWidget {
//   final Widget child;
//   final Size designSize;
//   final EdgeInsets padding;
//   final Alignment alignment;
//
//   const MinigameResponsiveFrame({
//     super.key,
//     required this.child,
//     this.designSize = const Size(800, 450), // Better default for landscape phones
//     this.padding = const EdgeInsets.all(0),
//     this.alignment = Alignment.center,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Padding(
//         padding: padding,
//         child: Align(
//           alignment: alignment,
//           child: FittedBox(
//             fit: BoxFit.scaleDown,
//             alignment: Alignment.center,
//             child: SizedBox(
//               width: designSize.width,
//               height: designSize.height,
//               child: child,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }