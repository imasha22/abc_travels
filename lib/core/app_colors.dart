import 'package:flutter/material.dart';

// Travel palette: ocean teal + sunset coral on a warm sand background.
const Color kPrimary = Color(0xFF0E7C86); // ocean teal
const Color kPrimaryDark = Color(0xFF0B3C49); // deep ocean
const Color kAccent = Color(0xFFFF7A59); // sunset coral (main buttons)
const Color kSand = Color(0xFFFBF7F0); // page background
const Color kMist = Color(0xFFE3F2F3); // light teal (chips, highlights)
const Color kInk = Color(0xFF14323A); // main text
const Color kMuted = Color(0xFF6B7F85); // secondary text
const Color kGold = Color(0xFFFFB400); // stars
const Color kField = Color(0xFFF1F4F4); // input background
const Color kLine = Color(0xFFE6E1D8); // thin borders

/// Soft card shadow used across the app.
const List<BoxShadow> kSoftShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 6)),
];