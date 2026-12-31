package io.selena.intent.core.ui;

import android.app.Activity;
import android.os.Bundle;
import android.widget.TextView;

/**
 * Placeholder settings screen for the skeleton build.
 * Real configuration UI comes after the interception engine (log-only MVP).
 */
public class MainActivity extends Activity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        TextView text = new TextView(this);
        text.setTextSize(16f);
        text.setPadding(48, 48, 48, 48);
        text.setText(
                "AndroidIntentInterception v0.1 (skeleton)\n\n"
                        + "1. Open your Vector / LSPosed manager.\n"
                        + "2. Enable this module.\n"
                        + "3. Recommended scope: System Framework (system_server)\n"
                        + "   plus any apps you want sender-side hooks in.\n\n"
                        + "The module currently only writes lifecycle lines\n"
                        + "tagged IntentIntercept to logcat.\n"
                        + "Try:  adb logcat -s IntentIntercept\n\n"
                        + "Intent + broadcast interception is the next step.");
        setContentView(text);
    }
} 
