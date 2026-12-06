import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/provider/stamp_rally_event/event_participation_provider.dart';

class EventParticipantCount extends ConsumerWidget {
  const EventParticipantCount({super.key, required this.eventCode});
  final String eventCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = eventParticipantCountProvider(eventCode);
    return ref.watch(provider).when(
          data: (count) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.people_outline),
              const SizedBox(width: 8),
              Text('参加人数：$count人'),
              IconButton(
                tooltip: '参加人数を更新',
                onPressed: () => ref.invalidate(provider),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          loading: () => const Center(child: Text('参加人数を取得中…')),
          error: (_, __) => Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('参加人数を取得できませんでした'),
              TextButton(
                onPressed: () => ref.invalidate(provider),
                child: const Text('再試行'),
              ),
            ],
          ),
        );
  }
}
