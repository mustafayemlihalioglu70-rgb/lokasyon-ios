// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$eventRepositoryHash() => r'08e594050c73f95db4b4289431b03f934060a157';

/// See also [eventRepository].
@ProviderFor(eventRepository)
final eventRepositoryProvider = AutoDisposeProvider<EventRepository>.internal(
  eventRepository,
  name: r'eventRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$eventRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef EventRepositoryRef = AutoDisposeProviderRef<EventRepository>;
String _$eventDetailNotifierHash() =>
    r'63d73763aad1d4497649757163d0f8dbe92241d3';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$EventDetailNotifier
    extends BuildlessAutoDisposeAsyncNotifier<Event> {
  late final String eventId;

  FutureOr<Event> build(
    String eventId,
  );
}

/// See also [EventDetailNotifier].
@ProviderFor(EventDetailNotifier)
const eventDetailNotifierProvider = EventDetailNotifierFamily();

/// See also [EventDetailNotifier].
class EventDetailNotifierFamily extends Family<AsyncValue<Event>> {
  /// See also [EventDetailNotifier].
  const EventDetailNotifierFamily();

  /// See also [EventDetailNotifier].
  EventDetailNotifierProvider call(
    String eventId,
  ) {
    return EventDetailNotifierProvider(
      eventId,
    );
  }

  @override
  EventDetailNotifierProvider getProviderOverride(
    covariant EventDetailNotifierProvider provider,
  ) {
    return call(
      provider.eventId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'eventDetailNotifierProvider';
}

/// See also [EventDetailNotifier].
class EventDetailNotifierProvider
    extends AutoDisposeAsyncNotifierProviderImpl<EventDetailNotifier, Event> {
  /// See also [EventDetailNotifier].
  EventDetailNotifierProvider(
    String eventId,
  ) : this._internal(
          () => EventDetailNotifier()..eventId = eventId,
          from: eventDetailNotifierProvider,
          name: r'eventDetailNotifierProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$eventDetailNotifierHash,
          dependencies: EventDetailNotifierFamily._dependencies,
          allTransitiveDependencies:
              EventDetailNotifierFamily._allTransitiveDependencies,
          eventId: eventId,
        );

  EventDetailNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.eventId,
  }) : super.internal();

  final String eventId;

  @override
  FutureOr<Event> runNotifierBuild(
    covariant EventDetailNotifier notifier,
  ) {
    return notifier.build(
      eventId,
    );
  }

  @override
  Override overrideWith(EventDetailNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: EventDetailNotifierProvider._internal(
        () => create()..eventId = eventId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        eventId: eventId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<EventDetailNotifier, Event>
      createElement() {
    return _EventDetailNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is EventDetailNotifierProvider && other.eventId == eventId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, eventId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin EventDetailNotifierRef on AutoDisposeAsyncNotifierProviderRef<Event> {
  /// The parameter `eventId` of this provider.
  String get eventId;
}

class _EventDetailNotifierProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<EventDetailNotifier, Event>
    with EventDetailNotifierRef {
  _EventDetailNotifierProviderElement(super.provider);

  @override
  String get eventId => (origin as EventDetailNotifierProvider).eventId;
}

String _$eventCommentsNotifierHash() =>
    r'4faa541b4835e6f5bdafec4a86865ea542636ac5';

abstract class _$EventCommentsNotifier
    extends BuildlessAutoDisposeAsyncNotifier<List<EventComment>> {
  late final String eventId;

  FutureOr<List<EventComment>> build(
    String eventId,
  );
}

/// See also [EventCommentsNotifier].
@ProviderFor(EventCommentsNotifier)
const eventCommentsNotifierProvider = EventCommentsNotifierFamily();

/// See also [EventCommentsNotifier].
class EventCommentsNotifierFamily
    extends Family<AsyncValue<List<EventComment>>> {
  /// See also [EventCommentsNotifier].
  const EventCommentsNotifierFamily();

  /// See also [EventCommentsNotifier].
  EventCommentsNotifierProvider call(
    String eventId,
  ) {
    return EventCommentsNotifierProvider(
      eventId,
    );
  }

  @override
  EventCommentsNotifierProvider getProviderOverride(
    covariant EventCommentsNotifierProvider provider,
  ) {
    return call(
      provider.eventId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'eventCommentsNotifierProvider';
}

/// See also [EventCommentsNotifier].
class EventCommentsNotifierProvider
    extends AutoDisposeAsyncNotifierProviderImpl<EventCommentsNotifier,
        List<EventComment>> {
  /// See also [EventCommentsNotifier].
  EventCommentsNotifierProvider(
    String eventId,
  ) : this._internal(
          () => EventCommentsNotifier()..eventId = eventId,
          from: eventCommentsNotifierProvider,
          name: r'eventCommentsNotifierProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$eventCommentsNotifierHash,
          dependencies: EventCommentsNotifierFamily._dependencies,
          allTransitiveDependencies:
              EventCommentsNotifierFamily._allTransitiveDependencies,
          eventId: eventId,
        );

  EventCommentsNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.eventId,
  }) : super.internal();

  final String eventId;

  @override
  FutureOr<List<EventComment>> runNotifierBuild(
    covariant EventCommentsNotifier notifier,
  ) {
    return notifier.build(
      eventId,
    );
  }

  @override
  Override overrideWith(EventCommentsNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: EventCommentsNotifierProvider._internal(
        () => create()..eventId = eventId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        eventId: eventId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<EventCommentsNotifier,
      List<EventComment>> createElement() {
    return _EventCommentsNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is EventCommentsNotifierProvider && other.eventId == eventId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, eventId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin EventCommentsNotifierRef
    on AutoDisposeAsyncNotifierProviderRef<List<EventComment>> {
  /// The parameter `eventId` of this provider.
  String get eventId;
}

class _EventCommentsNotifierProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<EventCommentsNotifier,
        List<EventComment>> with EventCommentsNotifierRef {
  _EventCommentsNotifierProviderElement(super.provider);

  @override
  String get eventId => (origin as EventCommentsNotifierProvider).eventId;
}

String _$eventParticipantsNotifierHash() =>
    r'5a118977b70a194b5adaac018f14972e42b9d185';

abstract class _$EventParticipantsNotifier
    extends BuildlessAutoDisposeAsyncNotifier<List<EventParticipant>> {
  late final String eventId;

  FutureOr<List<EventParticipant>> build(
    String eventId,
  );
}

/// See also [EventParticipantsNotifier].
@ProviderFor(EventParticipantsNotifier)
const eventParticipantsNotifierProvider = EventParticipantsNotifierFamily();

/// See also [EventParticipantsNotifier].
class EventParticipantsNotifierFamily
    extends Family<AsyncValue<List<EventParticipant>>> {
  /// See also [EventParticipantsNotifier].
  const EventParticipantsNotifierFamily();

  /// See also [EventParticipantsNotifier].
  EventParticipantsNotifierProvider call(
    String eventId,
  ) {
    return EventParticipantsNotifierProvider(
      eventId,
    );
  }

  @override
  EventParticipantsNotifierProvider getProviderOverride(
    covariant EventParticipantsNotifierProvider provider,
  ) {
    return call(
      provider.eventId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'eventParticipantsNotifierProvider';
}

/// See also [EventParticipantsNotifier].
class EventParticipantsNotifierProvider
    extends AutoDisposeAsyncNotifierProviderImpl<EventParticipantsNotifier,
        List<EventParticipant>> {
  /// See also [EventParticipantsNotifier].
  EventParticipantsNotifierProvider(
    String eventId,
  ) : this._internal(
          () => EventParticipantsNotifier()..eventId = eventId,
          from: eventParticipantsNotifierProvider,
          name: r'eventParticipantsNotifierProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$eventParticipantsNotifierHash,
          dependencies: EventParticipantsNotifierFamily._dependencies,
          allTransitiveDependencies:
              EventParticipantsNotifierFamily._allTransitiveDependencies,
          eventId: eventId,
        );

  EventParticipantsNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.eventId,
  }) : super.internal();

  final String eventId;

  @override
  FutureOr<List<EventParticipant>> runNotifierBuild(
    covariant EventParticipantsNotifier notifier,
  ) {
    return notifier.build(
      eventId,
    );
  }

  @override
  Override overrideWith(EventParticipantsNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: EventParticipantsNotifierProvider._internal(
        () => create()..eventId = eventId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        eventId: eventId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<EventParticipantsNotifier,
      List<EventParticipant>> createElement() {
    return _EventParticipantsNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is EventParticipantsNotifierProvider &&
        other.eventId == eventId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, eventId.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin EventParticipantsNotifierRef
    on AutoDisposeAsyncNotifierProviderRef<List<EventParticipant>> {
  /// The parameter `eventId` of this provider.
  String get eventId;
}

class _EventParticipantsNotifierProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<EventParticipantsNotifier,
        List<EventParticipant>> with EventParticipantsNotifierRef {
  _EventParticipantsNotifierProviderElement(super.provider);

  @override
  String get eventId => (origin as EventParticipantsNotifierProvider).eventId;
}

String _$eventCreationNotifierHash() =>
    r'ac9bd7732dca112e9a37e9259c3448e1bb96791c';

/// See also [EventCreationNotifier].
@ProviderFor(EventCreationNotifier)
final eventCreationNotifierProvider = AutoDisposeNotifierProvider<
    EventCreationNotifier, AsyncValue<void>>.internal(
  EventCreationNotifier.new,
  name: r'eventCreationNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$eventCreationNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$EventCreationNotifier = AutoDisposeNotifier<AsyncValue<void>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
