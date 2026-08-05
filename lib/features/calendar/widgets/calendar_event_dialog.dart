import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/shared.dart';
import '../../../core/domain/entities/calendar_event_entity.dart';
import '../providers/calendar_providers.dart';

/// Create / Edit Calendar Event dialog.
///
/// Fully self-contained: title, description, location, all-day switch,
/// start/end date + time pickers. Reuses shared Design System widgets.
Future<void> showCalendarEventDialog(
  BuildContext context,
  WidgetRef ref, {
  CalendarEventEntity? event,
  DateTime? initialDate,
}) async {
  final titleController = TextEditingController(text: event?.title ?? '');
  final descController = TextEditingController(text: event?.description ?? '');
  final locationController = TextEditingController(text: event?.location ?? '');
  bool isAllDay = event?.isAllDay ?? false;

  DateTime startTime = event?.startTime ??
      (initialDate != null
          ? DateTime(initialDate.year, initialDate.month, initialDate.day, DateTime.now().hour, DateTime.now().minute)
          : DateTime.now().add(const Duration(hours: 1)));
  DateTime endTime = event?.endTime ?? startTime.add(const Duration(hours: 1));

  await VyseraGenericModal.show(
    context,
    title: event == null ? '✨ Create New Event' : '✏️ Edit Event',
    child: StatefulBuilder(
      builder: (ctx, setStateModal) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VyseraTextField(
                label: 'Event Title',
                placeholder: 'e.g. Q4 Architecture Sync...',
                controller: titleController,
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Description',
                placeholder: 'Agenda topics, links, or notes...',
                controller: descController,
                maxLines: 2,
              ),
              const SizedBox(height: 12.0),
              VyseraTextField(
                label: 'Location / Meeting Link',
                placeholder: 'Google Meet, Zoom, Office...',
                controller: locationController,
              ),
              const SizedBox(height: 12.0),
              VyseraSwitch(
                label: 'All-Day Event',
                value: isAllDay,
                onChanged: (val) => setStateModal(() => isAllDay = val),
              ),
              const SizedBox(height: 16.0),
              const VyseraDivider(height: 8.0),
              const SizedBox(height: 8.0),
              Text('Start', style: Theme.of(ctx).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: startTime,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setStateModal(() {
                            startTime = DateTime(picked.year, picked.month, picked.day, startTime.hour, startTime.minute);
                            if (!isAllDay && endTime.isBefore(startTime)) {
                              endTime = startTime.add(const Duration(hours: 1));
                            }
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today_outlined, size: 16.0),
                      label: Text(_formatDate(startTime)),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isAllDay
                          ? null
                          : () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: TimeOfDay.fromDateTime(startTime),
                              );
                              if (picked != null) {
                                setStateModal(() {
                                  startTime = DateTime(startTime.year, startTime.month, startTime.day, picked.hour, picked.minute);
                                  if (endTime.isBefore(startTime)) {
                                    endTime = startTime.add(const Duration(hours: 1));
                                  }
                                });
                              }
                            },
                      icon: const Icon(Icons.access_time, size: 16.0),
                      label: Text(isAllDay ? 'All day' : _formatTime(startTime)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              Text('End', style: Theme.of(ctx).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: endTime,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setStateModal(() {
                            endTime = DateTime(picked.year, picked.month, picked.day, endTime.hour, endTime.minute);
                          });
                        }
                      },
                      icon: const Icon(Icons.calendar_today_outlined, size: 16.0),
                      label: Text(_formatDate(endTime)),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isAllDay
                          ? null
                          : () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: TimeOfDay.fromDateTime(endTime),
                              );
                              if (picked != null) {
                                setStateModal(() {
                                  endTime = DateTime(endTime.year, endTime.month, endTime.day, picked.hour, picked.minute);
                                });
                              }
                            },
                      icon: const Icon(Icons.access_time, size: 16.0),
                      label: Text(isAllDay ? 'All day' : _formatTime(endTime)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      VyseraButton(
        label: event == null ? 'Create Event' : 'Save Changes',
        onPressed: () async {
          final title = titleController.text.trim();
          if (title.isEmpty) {
            VyseraToastService.show(context, message: 'Event title is required', type: VyseraToastType.warning);
            return;
          }
          if (endTime.isBefore(startTime)) {
            VyseraToastService.show(context, message: 'End time must be after start time', type: VyseraToastType.warning);
            return;
          }

          Navigator.of(context).pop();
          final notifier = ref.read(calendarNotifierProvider.notifier);

          if (event == null) {
            final ok = await notifier.createEvent(
              title: title,
              description: descController.text.trim(),
              startTime: startTime,
              endTime: endTime,
              location: locationController.text.trim(),
              isAllDay: isAllDay,
            );
            if (context.mounted && ok) {
              VyseraToastService.show(context, message: 'Event "$title" scheduled!', type: VyseraToastType.success);
            }
          } else {
            final updated = CalendarEventEntity(
              id: event.id,
              title: title,
              description: descController.text.trim(),
              spaceId: event.spaceId,
              startTime: startTime,
              endTime: endTime,
              location: locationController.text.trim(),
              isAllDay: isAllDay,
              createdAt: event.createdAt,
              updatedAt: DateTime.now(),
            );
            final ok = await notifier.updateEvent(updated);
            if (context.mounted && ok) {
              VyseraToastService.show(context, message: 'Event updated!', type: VyseraToastType.success);
            }
          }
        },
      ),
    ],
  );
}

/// Detail sheet for a calendar event — supports edit & delete with confirmation.
class CalendarEventDetailSheet {
  static Future<void> show(BuildContext context, WidgetRef ref, CalendarEventEntity event) async {
    await VyseraGenericModal.show(
      context,
      title: '📅 Event Rincian',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  event.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
                ),
              ),
              const SizedBox(width: 8.0),
              if (event.isAllDay)
                const VyseraBadge(label: 'ALL DAY', variant: VyseraBadgeVariant.warning)
              else
                const VyseraBadge(label: 'TIMED', variant: VyseraBadgeVariant.primary),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16.0, color: Colors.indigo),
              const SizedBox(width: 6.0),
              Text(
                '${_formatDate(event.startTime)} ${_formatTime(event.startTime)} - ${_formatDate(event.endTime)} ${_formatTime(event.endTime)}',
                style: const TextStyle(fontSize: 13.0, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 4.0),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16.0, color: Colors.redAccent),
              const SizedBox(width: 6.0),
              Expanded(
                child: Text(
                  event.location.isEmpty ? 'No Location' : event.location,
                  style: const TextStyle(fontSize: 13.0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          const VyseraDivider(),
          const SizedBox(height: 8.0),
          Text(
            event.description.isEmpty ? 'Tidak ada deskripsi rincian.' : event.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
      actions: [
        VyseraButton(
          label: 'Edit Event',
          variant: VyseraButtonVariant.outline,
          onPressed: () {
            Navigator.of(context).pop();
            showCalendarEventDialog(context, ref, event: event);
          },
        ),
        VyseraButton(
          label: 'Delete Event',
          variant: VyseraButtonVariant.danger,
          onPressed: () {
            Navigator.of(context).pop();
            VyseraDeleteDialog.show(
              context,
              itemName: event.title,
              onDelete: () async {
                final ok = await ref.read(calendarNotifierProvider.notifier).deleteEvent(event.id);
                if (context.mounted && ok) {
                  VyseraToastService.show(context, message: 'Event deleted', type: VyseraToastType.info);
                }
              },
            );
          },
        ),
      ],
    );
  }
}

String _formatDate(DateTime d) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

String _formatTime(DateTime d) {
  final h = d.hour;
  final m = d.minute.toString().padLeft(2, '0');
  final period = h >= 12 ? 'PM' : 'AM';
  final hour12 = h % 12 == 0 ? 12 : h % 12;
  return '$hour12:$m $period';
}
