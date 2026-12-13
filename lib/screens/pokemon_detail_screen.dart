import 'package:flutter/material.dart';
import '../constants/app_design.dart';
import '../models/pokemon.dart';
import '../service/http_service.dart';
import '../utils/pokemon_formatter.dart';

class PokemonDetailScreen extends StatefulWidget {
  final PokemonItem pokemon;
  final HttpService httpService;

  const PokemonDetailScreen({
    super.key,
    required this.pokemon,
    required this.httpService,
  });

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  late Future<PokemonDetail> _detailFuture;
  bool _isShiny = false;

  @override
  void initState() {
    super.initState();
    _detailFuture = widget.httpService.fetchPokemonDetail(widget.pokemon.url);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PokemonDetail>(
      future: _detailFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text(PokemonFormatter.capitalize(widget.pokemon.name)),
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text(PokemonFormatter.capitalize(widget.pokemon.name)),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 52,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Gagal memuat detail: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: () {
                        setState(() {
                          _detailFuture = widget.httpService
                              .fetchPokemonDetail(widget.pokemon.url);
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final detail = snapshot.data!;
        final primaryType =
            detail.types.isNotEmpty ? detail.types.first : 'normal';
        final accentColor = PokemonTypeColors.fromType(primaryType);
        final totalStats = detail.stats.fold<int>(
          0,
          (sum, stat) => sum + stat.baseStat,
        );
        final activeArtworkUrl =
            (_isShiny && detail.shinySpriteUrl != null)
                ? detail.shinySpriteUrl
                : detail.spriteUrl;

        return Scaffold(
          backgroundColor: accentColor,
          body: Stack(
            children: [
              Positioned(
                right: -32,
                top: 28,
                child: Icon(
                  Icons.catching_pokemon,
                  size: 220,
                  color: AppColors.onAccent.withValues(alpha: 0.16),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _buildTopBar(context, detail),
                    const SizedBox(height: AppSpacing.sm),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 115),
                            decoration: const BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(AppRadius.sheet),
                              ),
                            ),
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.xl,
                                72,
                                AppSpacing.xl,
                                32,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildTypeChips(detail),
                                  const SizedBox(height: AppSpacing.xl),
                                  _buildAboutCard(detail, accentColor),
                                  const SizedBox(height: AppSpacing.lg),
                                  _buildAbilitiesCard(detail, accentColor),
                                  const SizedBox(height: AppSpacing.lg),
                                  _buildStatsCard(
                                    detail,
                                    accentColor,
                                    totalStats,
                                  ),
                                  if (detail.spritesGallery.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.lg),
                                    _buildSpritesGalleryCard(
                                      detail,
                                      accentColor,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          if (activeArtworkUrl != null)
                            Hero(
                              tag: 'pokemon-artwork-${widget.pokemon.name}',
                              child: Image.network(
                                activeArtworkUrl,
                                height: 175,
                                width: 175,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.catching_pokemon,
                                  size: 110,
                                  color: AppColors.onAccent,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, PokemonDetail detail) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.onAccent,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              PokemonFormatter.capitalize(detail.name),
              style: const TextStyle(
                color: AppColors.onAccent,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (detail.shinySpriteUrl != null) ...[
            InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: () => setState(() => _isShiny = !_isShiny),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _isShiny
                      ? AppColors.onAccent
                      : AppColors.onAccent.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: _isShiny
                          ? PokemonTypeColors.fromType(
                              detail.types.isNotEmpty
                                  ? detail.types.first
                                  : 'normal',
                            )
                          : AppColors.onAccent,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Shiny',
                      style: TextStyle(
                        color: _isShiny
                            ? PokemonTypeColors.fromType(
                                detail.types.isNotEmpty
                                    ? detail.types.first
                                    : 'normal',
                              )
                            : AppColors.onAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.onAccent.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              PokemonFormatter.formatId(detail.id),
              style: const TextStyle(
                color: AppColors.onAccent,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
    );
  }

  Widget _buildTypeChips(PokemonDetail detail) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      children: detail.types.map((type) {
        final color = PokemonTypeColors.fromType(type);
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            PokemonFormatter.capitalize(type),
            style: const TextStyle(
              color: AppColors.onAccent,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAboutCard(PokemonDetail detail, Color accentColor) {
    return _SectionCard(
      title: 'About',
      accentColor: accentColor,
      child: Row(
        children: [
          Expanded(
            child: _InfoMetric(
              icon: Icons.straighten_rounded,
              label: 'Height',
              value: '${detail.heightInMeters} m',
              accentColor: accentColor,
            ),
          ),
          Container(
            width: 1,
            height: 44,
            color: AppColors.border,
          ),
          Expanded(
            child: _InfoMetric(
              icon: Icons.monitor_weight_outlined,
              label: 'Weight',
              value: '${detail.weightInKg} kg',
              accentColor: accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbilitiesCard(PokemonDetail detail, Color accentColor) {
    return _SectionCard(
      title: 'Abilities',
      accentColor: accentColor,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: detail.abilities.map((ability) {
          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              PokemonFormatter.formatAbility(ability),
              style: TextStyle(
                color: accentColor.withValues(alpha: 0.95),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatsCard(
    PokemonDetail detail,
    Color accentColor,
    int totalStats,
  ) {
    return _SectionCard(
      title: 'Base Stats',
      trailing: Text(
        'Total: $totalStats',
        style: TextStyle(
          color: accentColor,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
      accentColor: accentColor,
      child: Column(
        children: detail.stats.map((stat) {
          final progress = (stat.baseStat / 200).clamp(0.0, 1.0);
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              children: [
                SizedBox(
                  width: 58,
                  child: Text(
                    PokemonFormatter.formatStatLabel(stat.name),
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${stat.baseStat}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: accentColor.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSpritesGalleryCard(PokemonDetail detail, Color accentColor) {
    return _SectionCard(
      title: 'Sprites',
      accentColor: accentColor,
      child: SizedBox(
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: detail.spritesGallery.length,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (context, index) {
            final sprite = detail.spritesGallery[index];
            return Container(
              width: 96,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Image.network(
                      sprite.url,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.catching_pokemon,
                        color: AppColors.iconMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    sprite.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Color accentColor;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.accentColor,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _InfoMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _InfoMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: accentColor),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
