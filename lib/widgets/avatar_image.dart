import 'dart:io';

import 'package:flutter/material.dart';

const defaultAvatarPath = 'assets/default_avatar.jpg';

class AvatarImage extends StatelessWidget {
  const AvatarImage({
    super.key,
    this.avatar,
    this.radius = 24,
  });

  final String? avatar;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final value = avatar?.trim() ?? '';

    return CircleAvatar(
      radius: radius,
      child: _buildImage(value, context),
    );
  }

  Widget _buildImage(String value, BuildContext context) {
    // Ảnh từ assets (bắt đầu bằng 'assets/')
    if (value.startsWith('assets/')) {
      return ClipOval(
        child: Image.asset(
          value,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
        ),
      );
    }

    // Ảnh từ gallery (đường dẫn file hệ thống)
    if (value.isNotEmpty) {
      return ClipOval(
        child: Image.file(
          File(value),
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _AvatarPlaceholder(radius: radius),
        ),
      );
    }

    // Fallback: không có ảnh
    return _AvatarPlaceholder(radius: radius);
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder({required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    // Không tải network/asset tuỳ ý trong widget test; avatar string vẫn lưu trong model.
    return Container(
      width: radius * 2,
      height: radius * 2,
      color: Theme.of(context).colorScheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        size: radius,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}
