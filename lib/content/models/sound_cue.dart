import 'package:equatable/equatable.dart';

/// A gentle, optional sound-effect trigger (`05_CONTENT_AND_LANGUAGE_GUIDE.md` §6).
///
/// [soundId] identifies a bundled sound asset key. MVP may not ship real
/// audio files; the reader treats an unknown/missing [soundId] as a no-op.
class SoundCue extends Equatable {
  const SoundCue({required this.soundId, required this.label});

  final String soundId;
  final String label;

  factory SoundCue.fromJson(Map<String, dynamic> json) {
    final soundId = json['sound_id'] as String?;
    final label = json['label'] as String?;
    if (soundId == null || soundId.trim().isEmpty) {
      throw ArgumentError('SoundCue.sound_id must not be empty');
    }
    return SoundCue(soundId: soundId, label: label ?? soundId);
  }

  Map<String, dynamic> toJson() => {'sound_id': soundId, 'label': label};

  @override
  List<Object?> get props => [soundId, label];
}
