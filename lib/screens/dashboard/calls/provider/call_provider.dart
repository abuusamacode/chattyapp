// Backward compatibility shim for legacy imports.
// Existing call screens import this file. It now re-exports the new production call provider.
// TODO: Migrate screens to import production_call_provider.dart directly then remove this shim.
export 'production_call_provider.dart'
    show
        currentCallProvider,
        currentGroupCallProvider,
        callStatusStreamProvider,
        groupCallStatusStreamProvider,
        callServiceProvider,
        groupCallServiceProvider;
