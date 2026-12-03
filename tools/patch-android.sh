#!/usr/bin/env bash
# Mengubah proyek Capacitor menjadi panel melayang (overlay) di atas aplikasi lain.
set -e
DIR=android/app/src/main/java/com/demo/panelpengembang
mkdir -p "$DIR"

cat > "$DIR/MainActivity.java" <<'JAVA'
package com.demo.panelpengembang;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.widget.Toast;

public class MainActivity extends Activity {
    private boolean asked = false;

    @Override
    protected void onResume() {
        super.onResume();
        if (Build.VERSION.SDK_INT >= 23 && !Settings.canDrawOverlays(this)) {
            if (!asked) {
                asked = true;
                Toast.makeText(this, "Izinkan 'Tampil di atas aplikasi lain', lalu buka lagi", Toast.LENGTH_LONG).show();
                startActivity(new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                        Uri.parse("package:" + getPackageName())));
            } else {
                finish();
            }
            return;
        }
        Intent i = new Intent(this, OverlayService.class);
        if (Build.VERSION.SDK_INT >= 26) {
            startForegroundService(i);
        } else {
            startService(i);
        }
        finish();
    }
}
JAVA

cat > "$DIR/OverlayService.java" <<'JAVA'
package com.demo.panelpengembang;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.Service;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.graphics.Color;
import android.graphics.PixelFormat;
import android.os.Build;
import android.os.IBinder;
import android.util.DisplayMetrics;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.LinearLayout;
import android.widget.TextView;

public class OverlayService extends Service {
    private WindowManager wm;
    private LinearLayout root;
    private WebView web;
    private WindowManager.LayoutParams lp;
    private int fullHeight;
    private boolean mini = false;

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        startAsForeground();
        if (root == null) {
            buildPanel();
        }
        return START_STICKY;
    }

    private void startAsForeground() {
        String ch = "panel_ch";
        NotificationManager nm = (NotificationManager) getSystemService(NOTIFICATION_SERVICE);
        Notification.Builder b;
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(new NotificationChannel(ch, "Panel", NotificationManager.IMPORTANCE_LOW));
            b = new Notification.Builder(this, ch);
        } else {
            b = new Notification.Builder(this);
        }
        b.setContentTitle("Panel Pengembang aktif")
                .setContentText("Panel melayang sedang berjalan")
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setOngoing(true);
        Notification n = b.build();
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(1, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE);
        } else {
            startForeground(1, n);
        }
    }

    private int dp(int v) {
        return (int) (v * getResources().getDisplayMetrics().density);
    }

    private TextView btn(String label) {
        TextView t = new TextView(this);
        t.setText(label);
        t.setTextColor(Color.WHITE);
        t.setTextSize(16);
        t.setPadding(dp(14), dp(6), dp(14), dp(6));
        return t;
    }

    private void buildPanel() {
        wm = (WindowManager) getSystemService(WINDOW_SERVICE);
        DisplayMetrics dm = getResources().getDisplayMetrics();
        int w = (int) (dm.widthPixels * 0.92f);
        fullHeight = (int) (dm.heightPixels * 0.6f);

        root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(Color.parseColor("#141922"));

        LinearLayout bar = new LinearLayout(this);
        bar.setOrientation(LinearLayout.HORIZONTAL);
        bar.setBackgroundColor(Color.parseColor("#1C232F"));
        bar.setPadding(dp(12), dp(4), dp(4), dp(4));

        TextView title = new TextView(this);
        title.setText("Panel Pengembang  (geser di sini)");
        title.setTextColor(Color.WHITE);
        title.setTextSize(13);
        title.setGravity(Gravity.CENTER_VERTICAL);
        bar.addView(title, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.MATCH_PARENT, 1f));

        TextView minBtn = btn("\u2013");
        TextView closeBtn = btn("\u2715");
        bar.addView(minBtn);
        bar.addView(closeBtn);

        web = new WebView(this);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        web.setWebViewClient(new WebViewClient());
        web.setBackgroundColor(Color.TRANSPARENT);
        web.loadUrl("file:///android_asset/public/index.html");

        root.addView(bar, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        root.addView(web, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        int type = Build.VERSION.SDK_INT >= 26
                ? WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                : WindowManager.LayoutParams.TYPE_PHONE;
        lp = new WindowManager.LayoutParams(w, fullHeight, type,
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL, PixelFormat.TRANSLUCENT);
        lp.gravity = Gravity.TOP | Gravity.START;
        lp.x = (dm.widthPixels - w) / 2;
        lp.y = (int) (dm.heightPixels * 0.12f);
        lp.softInputMode = WindowManager.LayoutParams.SOFT_INPUT_ADJUST_PAN;

        bar.setOnTouchListener(new View.OnTouchListener() {
            int sx, sy;
            float tx, ty;

            @Override
            public boolean onTouch(View v, MotionEvent e) {
                switch (e.getAction()) {
                    case MotionEvent.ACTION_DOWN:
                        sx = lp.x;
                        sy = lp.y;
                        tx = e.getRawX();
                        ty = e.getRawY();
                        return true;
                    case MotionEvent.ACTION_MOVE:
                        lp.x = sx + (int) (e.getRawX() - tx);
                        lp.y = sy + (int) (e.getRawY() - ty);
                        wm.updateViewLayout(root, lp);
                        return true;
                }
                return false;
            }
        });

        minBtn.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                mini = !mini;
                web.setVisibility(mini ? View.GONE : View.VISIBLE);
                lp.height = mini ? WindowManager.LayoutParams.WRAP_CONTENT : fullHeight;
                wm.updateViewLayout(root, lp);
            }
        });

        closeBtn.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                stopSelf();
            }
        });

        wm.addView(root, lp);
    }

    @Override
    public void onDestroy() {
        if (root != null && wm != null) {
            wm.removeView(root);
            root = null;
        }
        if (web != null) {
            web.destroy();
            web = null;
        }
        super.onDestroy();
    }
}
JAVA

python3 - <<'PY'
p = 'android/app/src/main/AndroidManifest.xml'
s = open(p, encoding='utf-8').read()
if 'OverlayService' not in s:
    perms = ('<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />\n'
             '    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />\n'
             '    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />\n'
             '    <application')
    svc = ('    <service android:name=".OverlayService" android:exported="false" '
           'android:foregroundServiceType="specialUse">\n'
           '            <property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE" '
           'android:value="panel_overlay" />\n'
           '        </service>\n'
           '    </application>')
    s = s.replace('<application', perms, 1)
    s = s.replace('</application>', svc, 1)
    open(p, 'w', encoding='utf-8').write(s)
print('Manifest dipatch')
PY
