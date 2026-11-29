import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class BintangTampil extends StatelessWidget {
  final double nilai;
  final double ukuran;
  const BintangTampil({super.key, required this.nilai, this.ukuran = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final IconData ikon;
        if (nilai >= i + 1) {
          ikon = Icons.star_rounded;
        } else if (nilai >= i + 0.5) {
          ikon = Icons.star_half_rounded;
        } else {
          ikon = Icons.star_outline_rounded;
        }
        return Icon(ikon, size: ukuran, color: AppColors.accent);
      }),
    );
  }
}

class BintangInput extends StatelessWidget {
  final int nilai;
  final ValueChanged<int> onChanged;
  final double ukuran;
  const BintangInput({
    super.key,
    required this.nilai,
    required this.onChanged,
    this.ukuran = 38,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final aktif = nilai >= i + 1;
        return GestureDetector(
          onTap: () => onChanged(i + 1),
          child: Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(
              aktif ? Icons.star_rounded : Icons.star_outline_rounded,
              size: ukuran,
              color: aktif ? AppColors.accent : AppColors.muted,
            ),
          ),
        );
      }),
    );
  }
}