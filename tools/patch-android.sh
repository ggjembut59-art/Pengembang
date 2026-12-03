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
import android.net.Uri;
import android.os.Build;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.text.InputType;
import android.util.DisplayMetrics;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputMethodManager;
import android.webkit.CookieManager;
import android.webkit.JavascriptInterface;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;

public class OverlayService extends Service {
    private static final String FOCUS_JS =
            "document.addEventListener('focusin',function(e){var t=e.target;"
            + "if(t&&(t.tagName==='INPUT'||t.tagName==='TEXTAREA'||t.isContentEditable)&&window.AndroidPanel){AndroidPanel.setFocus(true);}});"
            + "document.addEventListener('focusout',function(){setTimeout(function(){"
            + "var a=document.activeElement;"
            + "if(!(a&&(a.tagName==='INPUT'||a.tagName==='TEXTAREA'||a.isContentEditable))&&window.AndroidPanel){AndroidPanel.setFocus(false);}"
            + "},250);});";

    private WindowManager wm;
    private LinearLayout root;
    private LinearLayout browserBox;
    private WebView web;
    private WebView browser;
    private EditText urlBox;
    private TextView modeBtn;
    private WindowManager.LayoutParams lp;
    private final Handler handler = new Handler(Looper.getMainLooper());
    private int fullHeight, screenH, savedY, savedH;
    private boolean mini = false;
    private boolean typing = false;
    private boolean browserMode = false;
    private boolean browserLoaded = false;

    class Bridge {
        @JavascriptInterface
        public void setFocus(final boolean on) {
            handler.post(new Runnable() {
                @Override
                public void run() {
                    setTyping(on);
                }
            });
        }
    }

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
        t.setTextSize(14);
        t.setPadding(dp(10), dp(6), dp(10), dp(6));
        return t;
    }

    private WebView makeWeb() {
        WebView w = new WebView(this);
        WebSettings s = w.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        w.addJavascriptInterface(new Bridge(), "AndroidPanel");
        w.setWebViewClient(new WebViewClient() {
            @Override
            public void onPageFinished(WebView v, String url) {
                v.evaluateJavascript(FOCUS_JS, null);
                if (v == browser && urlBox != null && !urlBox.hasFocus() && url != null) {
                    urlBox.setText(url);
                }
            }
        });
        return w;
    }

    private String normalize(String q) {
        q = q.trim();
        if (q.length() == 0) {
            return null;
        }
        if (q.startsWith("http://") || q.startsWith("https://")) {
            return q;
        }
        if (q.contains(" ") || !q.contains(".")) {
            return "https://www.google.com/search?q=" + Uri.encode(q);
        }
        return "https://" + q;
    }

    private void goUrl() {
        String u = normalize(urlBox.getText().toString());
        if (u != null) {
            browser.loadUrl(u);
        }
        urlBox.clearFocus();
        root.requestFocus();
    }

    private void applyVisibility() {
        web.setVisibility(!mini && !browserMode ? View.VISIBLE : View.GONE);
        browserBox.setVisibility(!mini && browserMode ? View.VISIBLE : View.GONE);
        modeBtn.setText(browserMode ? "Panel" : "Web");
        root.requestFocus();
    }

    private void setTyping(boolean on) {
        if (root == null || on == typing) {
            return;
        }
        typing = on;
        InputMethodManager imm = (InputMethodManager) getSystemService(INPUT_METHOD_SERVICE);
        if (on) {
            savedY = lp.y;
            savedH = lp.height;
            lp.flags &= ~WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE;
            lp.softInputMode = WindowManager.LayoutParams.SOFT_INPUT_ADJUST_NOTHING;
            lp.y = dp(30);
            if (!mini) {
                lp.height = Math.min(fullHeight, (int) (screenH * 0.42f));
            }
            wm.updateViewLayout(root, lp);
            handler.postDelayed(new Runnable() {
                @Override
                public void run() {
                    if (root == null) {
                        return;
                    }
                    View t = root.findFocus();
                    if (t == null || t == root) {
                        t = browserMode ? browser : web;
                    }
                    t.requestFocus();
                    InputMethodManager m = (InputMethodManager) getSystemService(INPUT_METHOD_SERVICE);
                    if (m != null) {
                        m.showSoftInput(t, 0);
                    }
                }
            }, 150);
        } else {
            if (imm != null) {
                imm.hideSoftInputFromWindow(root.getWindowToken(), 0);
            }
            lp.flags |= WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE;
            lp.y = savedY;
            lp.height = savedH;
            wm.updateViewLayout(root, lp);
        }
    }

    private void buildPanel() {
        wm = (WindowManager) getSystemService(WINDOW_SERVICE);
        DisplayMetrics dm = getResources().getDisplayMetrics();
        screenH = dm.heightPixels;
        int w = (int) (dm.widthPixels * 0.92f);
        fullHeight = (int) (dm.heightPixels * 0.6f);

        root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(Color.parseColor("#141922"));
        root.setDescendantFocusability(ViewGroup.FOCUS_BEFORE_DESCENDANTS);
        root.setFocusable(true);
        root.setFocusableInTouchMode(true);

        LinearLayout bar = new LinearLayout(this);
        bar.setOrientation(LinearLayout.HORIZONTAL);
        bar.setBackgroundColor(Color.parseColor("#1C232F"));
        bar.setPadding(dp(12), dp(4), dp(4), dp(4));

        TextView title = new TextView(this);
        title.setText("Panel  (geser di sini)");
        title.setTextColor(Color.WHITE);
        title.setTextSize(13);
        title.setGravity(Gravity.CENTER_VERTICAL);
        bar.addView(title, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.MATCH_PARENT, 1f));

        modeBtn = btn("Web");
        TextView minBtn = btn("\u2013");
        TextView closeBtn = btn("\u2715");
        bar.addView(modeBtn);
        bar.addView(minBtn);
        bar.addView(closeBtn);

        CookieManager.getInstance().setAcceptCookie(true);

        web = makeWeb();
        web.setBackgroundColor(Color.TRANSPARENT);
        web.loadUrl("file:///android_asset/public/index.html");

        browserBox = new LinearLayout(this);
        browserBox.setOrientation(LinearLayout.VERTICAL);
        browserBox.setVisibility(View.GONE);

        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setBackgroundColor(Color.parseColor("#1C232F"));
        row.setPadding(dp(4), dp(2), dp(4), dp(4));

        TextView backBtn = btn("<");
        urlBox = new EditText(this);
        urlBox.setSingleLine(true);
        urlBox.setTextColor(Color.WHITE);
        urlBox.setHintTextColor(Color.parseColor("#7F8B9C"));
        urlBox.setHint("cari atau ketik alamat");
        urlBox.setTextSize(13);
        urlBox.setBackgroundColor(Color.parseColor("#232A34"));
        urlBox.setPadding(dp(10), dp(6), dp(10), dp(6));
        urlBox.setImeOptions(EditorInfo.IME_ACTION_GO);
        urlBox.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_URI);
        TextView goBtn = btn("Buka");
        TextView outBtn = btn("Luar");

        row.addView(backBtn);
        row.addView(urlBox, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        row.addView(goBtn);
        row.addView(outBtn);

        browser = makeWeb();
        CookieManager.getInstance().setAcceptThirdPartyCookies(browser, true);

        browserBox.addView(row, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        browserBox.addView(browser, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        root.addView(bar, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        root.addView(web, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));
        root.addView(browserBox, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        int type = Build.VERSION.SDK_INT >= 26
                ? WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                : WindowManager.LayoutParams.TYPE_PHONE;
        lp = new WindowManager.LayoutParams(w, fullHeight, type,
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL
                        | WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
                PixelFormat.TRANSLUCENT);
        lp.gravity = Gravity.TOP | Gravity.START;
        lp.x = (dm.widthPixels - w) / 2;
        lp.y = (int) (dm.heightPixels * 0.12f);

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

        modeBtn.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (typing) {
                    setTyping(false);
                }
                browserMode = !browserMode;
                if (browserMode && !browserLoaded) {
                    browserLoaded = true;
                    browser.loadUrl("https://www.google.com");
                }
                applyVisibility();
            }
        });

        minBtn.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (typing) {
                    setTyping(false);
                }
                mini = !mini;
                lp.height = mini ? WindowManager.LayoutParams.WRAP_CONTENT : fullHeight;
                applyVisibility();
                wm.updateViewLayout(root, lp);
            }
        });

        closeBtn.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                stopSelf();
            }
        });

        backBtn.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (browser.canGoBack()) {
                    browser.goBack();
                }
            }
        });

        goBtn.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                goUrl();
            }
        });

        outBtn.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                String u = browser.getUrl();
                if (u == null) {
                    u = "https://www.google.com";
                }
                try {
                    Intent i = new Intent(Intent.ACTION_VIEW, Uri.parse(u));
                    i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                    startActivity(i);
                } catch (Exception ignored) {
                }
            }
        });

        urlBox.setOnFocusChangeListener(new View.OnFocusChangeListener() {
            @Override
            public void onFocusChange(View v, boolean has) {
                setTyping(has);
            }
        });

        urlBox.setOnEditorActionListener(new TextView.OnEditorActionListener() {
            @Override
            public boolean onEditorAction(TextView v, int actionId, android.view.KeyEvent event) {
                goUrl();
                return true;
            }
        });

        wm.addView(root, lp);
        root.requestFocus();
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
        if (browser != null) {
            browser.destroy();
            browser = null;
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
