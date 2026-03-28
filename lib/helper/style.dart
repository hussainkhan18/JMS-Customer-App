import 'package:flutter/material.dart';

// const appColor = Color(0xff00C0C8);
const appColor = Color(0xff073f6f);

InputDecoration inputTextFieldDecoration(
  String val,
  IconData? icn, {
  IconData? suffixIcn,
}) {
  return InputDecoration(
    contentPadding: const EdgeInsets.all(14),
    labelText: val,
    floatingLabelStyle: const TextStyle(color: Colors.grey),
    prefixIcon: icn != null ? Icon(icn) : null,
    prefixIconColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return appColor;
      }
      return Colors.grey;
    }),
    suffixIcon: suffixIcn != null ? Icon(suffixIcn) : null,
    suffixIconColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return appColor;
      }
      return Colors.grey;
    }),
    floatingLabelBehavior: FloatingLabelBehavior.auto,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(
        width: 1,
        color: Colors.grey,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(
        width: 2,
        color: appColor,
      ),
    ),
    filled: true,
    fillColor: Colors.grey[100],
  );
}

simpleButton() {
  return ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: appColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      elevation: 0,
      textStyle: const TextStyle(
          fontFamily: 'medium', letterSpacing: 0.5, fontSize: 16));
}

outlineButton() {
  return OutlinedButton.styleFrom(
      foregroundColor: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      elevation: 0,
      textStyle: const TextStyle(
        fontFamily: 'medium',
        letterSpacing: 0.5,
        fontSize: 16,
      ));
}

// shadowContainer() {
//   return BoxDecoration(
//     // boxShadow: [
//     //   BoxShadow(
//     //     color: Colors.black.withValues(alpha: 0.35),
//     //     spreadRadius: 1,
//     //     blurRadius: 4,
//     //     offset: const Offset(0, 4),
//     //   ),
//     // ],
//     borderRadius: BorderRadius.circular(16),
//     // gradient: LinearGradient(
//     //   colors: [
//     //     appColor.withValues(alpha: 0.4),
//     //     appColor.withValues(alpha: 0.8),
//     //   ],
//     //   begin: Alignment.topLeft,
//     //   end: Alignment.bottomRight,
//     // ),
//   );
// }
// shadowContainer() {
//   return BoxDecoration(
//     boxShadow: [
//       BoxShadow(
//         color: Colors.black.withValues(alpha: 0.35),
//         spreadRadius: 1,
//         blurRadius: 4,
//         offset: const Offset(0, 4),
//       ),
//     ],

//     borderRadius: const BorderRadius.all(Radius.circular(16)),
//     color: Colors.white,
//   );
// }

BoxDecoration shadowContainer({
  required Color startColor,
  required Color endColor,
}) {
  return BoxDecoration(
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.35),
        spreadRadius: 1,
        blurRadius: 4,
        offset: const Offset(0, 4),
      ),
    ],
    gradient: LinearGradient(
      colors: [
        startColor,
        endColor,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    color: Colors.white,
  );
}

pageTitle() {
  return const TextStyle(
      color: Colors.black, fontFamily: 'semi-bold', fontSize: 20);
}

roundImage(val) {
  return BoxDecoration(
      color: Colors.grey[300],
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      image: DecorationImage(image: AssetImage('$val'), fit: BoxFit.cover));
}

bottomBorder() {
  return BoxDecoration(
      border: Border(bottom: BorderSide(width: 1, color: (Colors.grey[300])!)));
}

offContainer() {
  return const BoxDecoration(
      borderRadius: BorderRadius.all(Radius.circular(5)),
      color: Color.fromARGB(255, 255, 185, 48));
}

offLabel() {
  return const TextStyle(color: Colors.white, fontFamily: 'medium');
}
