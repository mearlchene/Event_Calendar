import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../controllers/event_controller.dart';
import '../core/app_colors.dart';
import '../core/event_helpers.dart';
import '../core/task_helpers.dart';
import '../models/event_model.dart';
import '../views/event_details_page.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final bool highlight;
  final int? attended; // shown on the right when not null
  final VoidCallback? onTap; // default: open Event Details
  const EventCard({
    super.key,
    required this.event,
    this.highlight = false,
    this.attended,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = highlight ? AppColors.green600 : AppColors.green50;
    final fg = highlight ? AppColors.white : AppColors.green900;
    final sub = highlight ? AppColors.white : AppColors.green700;
    final meta =
        '${weekdayShort(event.startsAt)} · ${formatTime(event.startsAt)}${event.venue.isEmpty ? '' : ' · ${event.venue}'}';
    final mine = EventController.instance.isMine(event);
    final by = mine
        ? 'Your event'
        : 'by ${AuthController.instance.nameOf(event.owner)}';
    final fee = event.regFee > 0 ? ' · Fee ${formatFee(event.regFee)}' : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap:
              onTap ??
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EventDetailsPage(eventId: event.id),
                ),
              ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 64,
                  decoration: BoxDecoration(
                    color: highlight
                        ? const Color(0x33000000)
                        : AppColors.green100,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${event.startsAt.day}',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: fg,
                        ),
                      ),
                      Text(
                        monthShort(event.startsAt),
                        style: TextStyle(fontSize: 12, color: fg),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meta,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: sub),
                      ),
                      Text(
                        '$by$fee',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: mine
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: sub,
                        ),
                      ),
                    ],
                  ),
                ),
                if (attended != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      '$attended attended',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ),
                Icon(Icons.chevron_right, color: sub),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
