import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_language.dart';
import '../../comment_models.dart';
import '../../core_bridge.dart';
import '../../models.dart';
import 'playback_sheets.dart';

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({
    super.key,
    required this.repository,
    required this.drama,
  });

  final AppRepository repository;
  final Drama drama;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  DramaComments? _data;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await widget.repository.comments(widget.drama);
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is AppFailure ? error.message : error.toString();
        _loading = false;
      });
    }
  }

  String _formatCount(String raw) {
    final text = raw.trim();
    final value = int.tryParse(text);
    if (value == null || value < 0) return text;
    String scaled(double number) {
      final fixed = number.toStringAsFixed(1);
      return fixed.endsWith('.0')
          ? fixed.substring(0, fixed.length - 2)
          : fixed;
    }

    if (value >= 100000000) return '${scaled(value / 100000000)}亿';
    if (value >= 10000) return '${scaled(value / 10000)}万';
    return '$value';
  }

  String _date(int seconds) {
    if (seconds <= 0) return '';
    final time = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    return '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')}';
  }

  Widget _header(BuildContext context, DramaComments? data) {
    final colors = Theme.of(context).colorScheme;
    final total = data?.total ?? 0;
    return SheetHeader(
      children: [
        Expanded(
          child: Row(
            spacing: 8,
            children: [
              Text(tr('评论'), style: sheetTitle),
              if (data != null && total > 0)
                Text(
                  tr('共 {0} 条', [_formatCount('$total')]),
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
          tooltip: tr('关闭'),
        ),
      ],
    );
  }

  Widget _commentTile(BuildContext context, DramaComment comment) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final initial = comment.user.isEmpty
        ? '?'
        : String.fromCharCode(comment.user.runes.first);
    final date = _date(comment.time);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: colors.secondaryContainer,
            foregroundColor: colors.onSecondaryContainer,
            child: Text(
              initial,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        comment.user,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (date.isNotEmpty)
                      Text(
                        date,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  comment.content,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 8),
                Row(
                  spacing: 12,
                  children: [
                    if (comment.likes.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4,
                        children: [
                          Icon(
                            Icons.favorite_border_rounded,
                            size: 15,
                            color: colors.onSurfaceVariant,
                          ),
                          Text(
                            _formatCount(comment.likes),
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    if (comment.rating > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 3,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: colors.primary,
                          ),
                          Text(
                            '${comment.rating}',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error case final error?) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Text(error, textAlign: TextAlign.center),
              OutlinedButton(
                onPressed: () => unawaited(_load()),
                child: Text(tr('重试')),
              ),
            ],
          ),
        ),
      );
    }
    final data = _data;
    if (data == null || data.items.isEmpty) {
      return Center(child: Text(tr('暂无评论')));
    }
    final colors = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: data.items.length + 1,
        separatorBuilder: (context, index) => index == 0
            ? const SizedBox.shrink()
            : Divider(
                height: 1,
                indent: 64,
                color: colors.outlineVariant.withValues(alpha: .5),
              ),
        itemBuilder: (context, index) {
          if (index == data.items.length) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                data.total > data.items.length
                    ? tr('已显示前 {0} 条 · 共 {1} 条', [
                        data.items.length,
                        _formatCount('${data.total}'),
                      ])
                    : tr('共 {0} 条评论', [_formatCount('${data.total}')]),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            );
          }
          return _commentTile(context, data.items[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _header(context, _data),
      Expanded(child: _body(context)),
    ],
  );
}