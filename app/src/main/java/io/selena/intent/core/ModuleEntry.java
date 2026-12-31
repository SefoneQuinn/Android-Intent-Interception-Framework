package io.selena.intent.core;

import android.util.Log;

import androidx.annotation.NonNull;

import io.github.libxposed.api.XposedModule;

/**
 * AndroidIntentInterception module entry point (modern libxposed API 102, for Vector).
 *
 * v0.1 SKELETON: logs lifecycle callbacks only. No hooks are installed yet.
 * The intent/broadcast interception logic will be added here (and in
 * system_server) once the behaviour spec is finalised.
 *
 * Scope notes (see scope.list / module.prop):
 *  - "system" is the special virtual package that loads this module into
 *    system_server, where onSystemServerStarting() runs.
 *  - Other packages can be added to the scope by the user in the Vector
 *    manager (staticScope=false), so sender-side hooks can run inside
 *    chosen apps.
 */
public class ModuleEntry extends XposedModule {

    // Short log tag (log tags should stay well under Android's length limits)
    static final String TAG = "IntentIntercept";

    @Override
    public void onModuleLoaded(@NonNull ModuleLoadedParam param) {
        log(Log.INFO, TAG, "onModuleLoaded: process=" + param.getProcessName()
                + " framework=" + getFrameworkName()
                + " (" + getFrameworkVersionCode() + ")"
                + " api=" + getApiVersion());
    }

    @Override
    public void onSystemServerStarting(@NonNull SystemServerStartingParam param) {
        log(Log.INFO, TAG, "onSystemServerStarting: classLoader=" + param.getClassLoader());
        // TODO(next step): install system-side intent/broadcast dispatch
        // hooks here (ActivityManagerService / broadcast queue), log-only first.
    }

    @Override
    public void onPackageLoaded(@NonNull PackageLoadedParam param) {
        log(Log.INFO, TAG, "onPackageLoaded: package=" + param.getPackageName()
                + " process=" + param.getProcessName()
                + " first=" + param.isFirstPackage());
    }

    @Override
    public void onPackageReady(@NonNull PackageReadyParam param) {
        if (!param.isFirstPackage()) {
            return;
        }
        log(Log.INFO, TAG, "onPackageReady: package=" + param.getPackageName()
                + " classLoader=" + param.getClassLoader());
        // TODO(next step): install sender-side intent hooks here for scoped
        // apps: startActivity / startActivityForResult / startService /
        // startForegroundService / sendBroadcast / sendOrderedBroadcast.
    }

    @Override
    public boolean onHotReloading(@NonNull HotReloadingParam param) {
        // No hook state to preserve yet in the skeleton. Keep hot reload on
        // so updated APKs can reload without a full process restart.
        log(Log.INFO, TAG, "onHotReloading");
        return true;
    }

    @Override
    public void onHotReloaded(@NonNull HotReloadedParam param) {
        log(Log.INFO, TAG, "onHotReloaded: process=" + param.getProcessName()
                + " oldHooks=" + param.getOldHookHandles().size());
        for (HookHandle handle : param.getOldHookHandles()) {
            handle.unhook();
        }
        // Re-installation of hooks after hot reload will be added together
        // with the first real hooks.
    }
}
