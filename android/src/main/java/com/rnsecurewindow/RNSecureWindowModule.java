package com.rnsecurewindow;

import android.app.Activity;
import android.view.WindowManager;

import androidx.annotation.NonNull;

import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactContextBaseJavaModule;
import com.facebook.react.bridge.ReactMethod;
import com.facebook.react.bridge.UiThreadUtil;

public class RNSecureWindowModule extends ReactContextBaseJavaModule {

    public static final String NAME = "RNSecureWindow";

    private static int refCount = 0;

    public RNSecureWindowModule(ReactApplicationContext reactContext) {
        super(reactContext);
    }

    @NonNull
    @Override
    public String getName() {
        return NAME;
    }

    @ReactMethod
    public void enable() {
        UiThreadUtil.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                refCount++;
                if (refCount == 1) {
                    Activity activity = getCurrentActivity();
                    if (activity != null) {
                        activity.getWindow().setFlags(
                                WindowManager.LayoutParams.FLAG_SECURE,
                                WindowManager.LayoutParams.FLAG_SECURE);
                    }
                }
            }
        });
    }

    @ReactMethod
    public void disable() {
        UiThreadUtil.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                refCount = Math.max(0, refCount - 1);
                if (refCount == 0) {
                    Activity activity = getCurrentActivity();
                    if (activity != null) {
                        activity.getWindow().clearFlags(
                                WindowManager.LayoutParams.FLAG_SECURE);
                    }
                }
            }
        });
    }
}
