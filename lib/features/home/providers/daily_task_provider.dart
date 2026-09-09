import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../children/providers/children_provider.dart';

/// Модель «Задания дня».
class DailyTask {
  const DailyTask({
    required this.title,
    required this.minutes,
    required this.description,
    required this.icon,
  });

  final String title;
  final int minutes;
  final String description;
  final IconData icon;
}

const _genericTask = DailyTask(
  title: 'Контрастные картинки',
  minutes: 5,
  description:
      'Покажите малышу чёрно-белые изображения на расстоянии 25–30 см. Развивает зрение и фокусировку.',
  icon: Icons.visibility_outlined,
);

const _tasks0to6 = [
  DailyTask(
    title: 'Тактильные мешочки',
    minutes: 10,
    description:
        'Давайте малышу трогать мешочки из разных тканей, описывайте ощущения: «мягкое», «колючее».',
    icon: Icons.back_hand_outlined,
  ),
  DailyTask(
    title: 'Погремушки с разным звуком',
    minutes: 10,
    description:
        'Трясите погремушку слева и справа, побуждая ребёнка тянуться и хватать.',
    icon: Icons.music_note_outlined,
  ),
];

const _tasks6to12 = [
  DailyTask(
    title: '«Сорока-ворона»',
    minutes: 5,
    description:
        'Водите пальчиком по ладошке малыша, загибая пальчики. Развивает мелкую моторику и речь.',
    icon: Icons.handshake_outlined,
  ),
  DailyTask(
    title: 'Полоса препятствий',
    minutes: 15,
    description:
        'Разложите подушки «горами» и поманите игрушкой. Ползание развивает межполушарные связи.',
    icon: Icons.terrain_outlined,
  ),
];

const _tasks12to24 = [
  DailyTask(
    title: '«Что в мешке?»',
    minutes: 10,
    description:
        'Ребёнок на ощупь угадывает знакомые предметы в мешке, потом достаёт и называет их.',
    icon: Icons.travel_explore_outlined,
  ),
  DailyTask(
    title: 'Сюжетная игра с куклой',
    minutes: 20,
    description:
        'Вместе «кормите» и «укладывайте» куклу, комментируя действия. Развивает речь и мышление.',
    icon: Icons.child_care_outlined,
  ),
];

const _tasks24plus = [
  DailyTask(
    title: 'Рисование пальчиками',
    minutes: 15,
    description:
        'Свободное творчество пальчиковыми красками. Не учите «правильно» — пусть экспериментирует.',
    icon: Icons.brush_outlined,
  ),
  DailyTask(
    title: 'Пазлы из 2–4 частей',
    minutes: 10,
    description:
        'Собирайте разрезные картинки вместе. Развивает логику и визуальное восприятие.',
    icon: Icons.extension_outlined,
  ),
];

/// Задание дня: подбирается по возрасту выбранного ребёнка
/// и меняется каждый день (ротация по дате).
final dailyTaskProvider = Provider<DailyTask>((ref) {
  final child = ref.watch(selectedChildProvider);
  if (child == null) return _genericTask;

  final List<DailyTask> pool;
  final months = child.ageMonths;
  if (months < 6) {
    pool = _tasks0to6;
  } else if (months < 12) {
    pool = _tasks6to12;
  } else if (months < 24) {
    pool = _tasks12to24;
  } else {
    pool = _tasks24plus;
  }

  // Каждый день — новое задание из пула
  return pool[DateTime.now().day % pool.length];
});
