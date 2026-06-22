import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../bloc/settings/settings_state.dart';
import '../bloc/settings/settings_bloc.dart';

class DataSaverImage extends StatelessWidget {
  final String? networkUrl;
  final String? assetPath;
  final double width;
  final double height;
  final BoxFit fit;

  const DataSaverImage.network({
    super.key,
    required this.networkUrl,
    this.width = 48,
    this.height = 48,
    this.fit = BoxFit.cover,
    this.assetPath,
  });

  const DataSaverImage.asset({
    super.key,
    required this.assetPath,
    this.width = double.infinity,
    this.height = 200,
    this.fit = BoxFit.cover,
    this.networkUrl,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state.dataSaverEnabled) {
          return _buildPlaceholder();
        }
        if (networkUrl != null && networkUrl!.isNotEmpty) {
          return Image.network(
            networkUrl!,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
          );
        }
        if (assetPath != null && assetPath!.isNotEmpty) {
          return Image.asset(
            assetPath!,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
          );
        }
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppTheme.goldGradient.colors.map((c) => c.withOpacity(0.3)).toList(),
          begin: AppTheme.goldGradient.begin,
          end: AppTheme.goldGradient.end,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(Remix.image_line, color: Colors.white.withValues(alpha: 0.5), size: 24),
      ),
    );
  }
}
