#!/usr/bin/env bash
# Crosshair: titik bidik melayang dengan tampilan elegan dan logo baru.
set -e
DIR=android/app/src/main/java/com/demo/panelpengembang
RES=android/app/src/main/res
mkdir -p "$DIR" "$RES/drawable" "$RES/mipmap-anydpi-v26"

cat > "$DIR/CrosshairView.java" <<'JAVA'
package com.demo.panelpengembang;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.RectF;
import android.view.View;
import java.io.File;

public class CrosshairView extends View {
    public int shape = 0;
    public int color = Color.RED;
    public int alpha = 255;
    public float sizePx = 80f;
    public Bitmap bmp = null;
    private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final RectF dst = new RectF();

    public CrosshairView(Context c) {
        super(c);
        p.setFilterBitmap(true);
    }

    public static Bitmap load(Context c) {
        File f = new File(c.getFilesDir(), "crosshair.png");
        if (!f.exists()) {
            return null;
        }
        return BitmapFactory.decodeFile(f.getPath());
    }

    @Override
    protected void onDraw(Canvas c) {
        float cx = getWidth() / 2f;
        float cy = getHeight() / 2f;
        float r = sizePx / 2f;
        if (bmp != null) {
            float s = Math.min(sizePx / bmp.getWidth(), sizePx / bmp.getHeight());
            float w = bmp.getWidth() * s / 2f;
            float h = bmp.getHeight() * s / 2f;
            dst.set(cx - w, cy - h, cx + w, cy + h);
            p.setStyle(Paint.Style.FILL);
            p.setColor(Color.WHITE);
            p.setAlpha(alpha);
            c.drawBitmap(bmp, null, dst, p);
            return;
        }
        float th = Math.max(2f, sizePx / 14f);
        for (int pass = 0; pass < 2; pass++) {
            boolean o = pass == 0;
            p.setColor(o ? Color.BLACK : color);
            p.setAlpha(o ? (int) (alpha * 0.7f) : alpha);
            p.setStrokeCap(Paint.Cap.ROUND);
            p.setStrokeWidth(o ? th + 3f : th);
            if (shape == 1) {
                p.setStyle(Paint.Style.FILL);
                c.drawCircle(cx, cy, th * 1.8f + (o ? 1.5f : 0f), p);
            } else if (shape == 2) {
                p.setStyle(Paint.Style.STROKE);
                c.drawCircle(cx, cy, r * 0.8f, p);
                p.setStyle(Paint.Style.FILL);
                c.drawCircle(cx, cy, th * 1.2f + (o ? 1.5f : 0f), p);
            } else if (shape == 3) {
                p.setStyle(Paint.Style.STROKE);
                float g = r * 0.3f;
                c.drawLine(cx - r, cy, cx - g, cy, p);
                c.drawLine(cx + g, cy, cx + r, cy, p);
                c.drawLine(cx, cy - r, cx, cy - g, p);
                c.drawLine(cx, cy + g, cx, cy + r, p);
            } else {
                p.setStyle(Paint.Style.STROKE);
                c.drawLine(cx - r, cy, cx + r, cy, p);
                c.drawLine(cx, cy - r, cx, cy + r, p);
            }
        }
    }
}
JAVA

cat > "$DIR/MainActivity.java" <<'JAVA'
package com.demo.panelpengembang;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.res.ColorStateList;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.SeekBar;
import android.widget.TextView;
import android.widget.Toast;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;

public class MainActivity extends Activity {
    static final int REQ_IMG = 11;
    static final int MATCH = ViewGroup.LayoutParams.MATCH_PARENT;
    static final int WRAP = ViewGroup.LayoutParams.WRAP_CONTENT;
    static final int[] COLORS = {0xFFFF3B30, 0xFF34D399, 0xFFFFFFFF, 0xFFFFD60A, 0xFF22D3EE, 0xFFFF7A1A};
    static final String[] SHAPES = {"Plus", "Titik", "Cincin", "Celah"};
    static final int BG = 0xFF0B0D12;
    static final int CARD = 0xFF141821;
    static final int LINE = 0x22FFFFFF;
    static final int TX = 0xFFEEF1F6;
    static final int MU = 0xFF8A93A3;
    static final int A1 = 0xFFFFB020;
    static final int A2 = 0xFFFF5A1F;

    interface IntCb {
        void on(int v);
    }

    private SharedPreferences sp;
    private LinearLayout root;
    private CrosshairView preview;
    private TextView startBtn, lockBtn, sizeVal, alphaVal, imgNote;
    private final TextView[] chips = new TextView[4];
    private final View[] dots = new View[6];
    private final Handler handler = new Handler(Looper.getMainLooper());
    private Bitmap cached = null;
    private long cachedV = -1;

    static class LogoView extends View {
        private final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);

        LogoView(Context c) {
            super(c);
        }

        @Override
        protected void onDraw(Canvas c) {
            float w = getWidth();
            float h = getHeight();
            float cx = w / 2f;
            float cy = h / 2f;
            float rad = w * 0.23f;
            p.setStyle(Paint.Style.FILL);
            p.setShader(new LinearGradient(0, 0, 0, h, 0xFF1F2536, 0xFF090B10, Shader.TileMode.CLAMP));
            c.drawRoundRect(new RectF(0, 0, w, h), rad, rad, p);
            p.setShader(null);
            p.setStyle(Paint.Style.STROKE);
            p.setColor(0x26FFFFFF);
            p.setStrokeWidth(2f);
            c.drawRoundRect(new RectF(1, 1, w - 1, h - 1), rad, rad, p);
            p.setShader(new LinearGradient(0, 0, w, h, A1, A2, Shader.TileMode.CLAMP));
            p.setStrokeCap(Paint.Cap.ROUND);
            p.setStrokeWidth(w * 0.042f);
            c.drawCircle(cx, cy, w * 0.2417f, p);
            float n = w * 0.30f;
            float f = w * 0.367f;
            c.drawLine(cx, cy - f, cx, cy - n, p);
            c.drawLine(cx, cy + n, cx, cy + f, p);
            c.drawLine(cx - f, cy, cx - n, cy, p);
            c.drawLine(cx + n, cy, cx + f, cy, p);
            p.setStyle(Paint.Style.FILL);
            c.drawCircle(cx, cy, w * 0.046f, p);
            p.setShader(null);
        }
    }

    private int dp(int v) {
        return (int) (v * getResources().getDisplayMetrics().density);
    }

    private GradientDrawable box(int fill, int radius, int stroke) {
        GradientDrawable g = new GradientDrawable();
        g.setColor(fill);
        g.setCornerRadius(dp(radius));
        if (stroke != 0) {
            g.setStroke(dp(1), stroke);
        }
        return g;
    }

    private TextView text(String s, int sz, int col, boolean bold) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(sz);
        t.setTextColor(col);
        if (bold) {
            t.setTypeface(Typeface.DEFAULT_BOLD);
        }
        return t;
    }

    private TextView button(String s) {
        TextView t = text(s, 13, TX, false);
        t.setGravity(Gravity.CENTER);
        t.setPadding(dp(6), dp(11), dp(6), dp(11));
        t.setBackground(box(0x0DFFFFFF, 12, LINE));
        return t;
    }

    private LinearLayout.LayoutParams lay(int hDp, int l, int t, int r, int b) {
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(MATCH, hDp <= 0 ? WRAP : dp(hDp));
        p.setMargins(dp(l), dp(t), dp(r), dp(b));
        return p;
    }

    private LinearLayout.LayoutParams w1() {
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(0, WRAP, 1f);
        p.setMargins(dp(3), dp(3), dp(3), dp(3));
        return p;
    }

    private LinearLayout hrow() {
        LinearLayout r = new LinearLayout(this);
        r.setOrientation(LinearLayout.HORIZONTAL);
        r.setGravity(Gravity.CENTER_VERTICAL);
        return r;
    }

    private LinearLayout card(String title) {
        LinearLayout c = new LinearLayout(this);
        c.setOrientation(LinearLayout.VERTICAL);
        c.setBackground(box(CARD, 18, LINE));
        c.setPadding(dp(16), dp(14), dp(16), dp(16));
        TextView t = text(title, 11, MU, true);
        t.setLetterSpacing(0.12f);
        c.addView(t, lay(0, 0, 0, 0, 10));
        root.addView(c, lay(0, 0, 0, 0, 12));
        return c;
    }

    private SeekBar seek(int max, int val, final IntCb cb) {
        SeekBar s = new SeekBar(this);
        s.setMax(max);
        s.setProgress(val);
        s.setProgressTintList(ColorStateList.valueOf(A1));
        s.setThumbTintList(ColorStateList.valueOf(A1));
        s.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
            @Override
            public void onProgressChanged(SeekBar b, int p, boolean u) {
                if (u) {
                    cb.on(p);
                }
            }

            @Override
            public void onStartTrackingTouch(SeekBar b) {
            }

            @Override
            public void onStopTrackingTouch(SeekBar b) {
            }
        });
        return s;
    }

    @Override
    protected void onCreate(Bundle state) {
        setTheme(android.R.style.Theme_DeviceDefault_NoActionBar);
        super.onCreate(state);
        sp = getSharedPreferences("xh", MODE_PRIVATE);
        getWindow().setBackgroundDrawable(new ColorDrawable(BG));
        getWindow().setStatusBarColor(BG);
        getWindow().setNavigationBarColor(BG);

        ScrollView sv = new ScrollView(this);
        sv.setFillViewport(true);
        root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(18), dp(20), dp(18), dp(28));
        sv.addView(root, new ViewGroup.LayoutParams(MATCH, WRAP));

        LinearLayout head = hrow();
        head.addView(new LogoView(this), new LinearLayout.LayoutParams(dp(56), dp(56)));
        LinearLayout tt = new LinearLayout(this);
        tt.setOrientation(LinearLayout.VERTICAL);
        tt.setPadding(dp(14), 0, 0, 0);
        tt.addView(text("Crosshair", 22, TX, true));
        tt.addView(text("Titik bidik melayang", 13, MU, false));
        head.addView(tt);
        root.addView(head, lay(0, 0, 0, 0, 16));

        startBtn = text("", 16, 0xFF14100A, true);
        startBtn.setGravity(Gravity.CENTER);
        startBtn.setOnClickListener(v -> toggleService());
        root.addView(startBtn, lay(54, 0, 0, 0, 14));

        FrameLayout pv = new FrameLayout(this);
        GradientDrawable pg = new GradientDrawable(GradientDrawable.Orientation.TL_BR,
                new int[]{0xFF222A3D, 0xFF0B0D12});
        pg.setCornerRadius(dp(18));
        pg.setStroke(dp(1), LINE);
        pv.setBackground(pg);
        pv.setClipToOutline(true);
        preview = new CrosshairView(this);
        pv.addView(preview, new FrameLayout.LayoutParams(MATCH, MATCH));
        root.addView(pv, lay(150, 0, 0, 0, 12));

        LinearLayout c1 = card("BENTUK");
        LinearLayout row = hrow();
        for (int i = 0; i < 4; i++) {
            final int idx = i;
            TextView t = text(SHAPES[i], 13, TX, false);
            t.setGravity(Gravity.CENTER);
            t.setPadding(dp(4), dp(11), dp(4), dp(11));
            t.setOnClickListener(v -> {
                sp.edit().putInt("shape", idx).apply();
                refreshAll();
            });
            chips[i] = t;
            row.addView(t, w1());
        }
        c1.addView(row);
        LinearLayout row2 = hrow();
        TextView pick = button("Pilih gambar");
        pick.setOnClickListener(v -> pickImage());
        TextView clear = button("Hapus gambar");
        clear.setOnClickListener(v -> {
            File f = new File(getFilesDir(), "crosshair.png");
            if (f.exists()) {
                f.delete();
            }
            sp.edit().putBoolean("img", false).putLong("imgv", System.currentTimeMillis()).apply();
            refreshAll();
        });
        row2.addView(pick, w1());
        row2.addView(clear, w1());
        c1.addView(row2);
        imgNote = text("", 12, MU, false);
        c1.addView(imgNote, lay(0, 4, 6, 0, 0));

        LinearLayout c2 = card("WARNA");
        LinearLayout dr = hrow();
        for (int i = 0; i < COLORS.length; i++) {
            final int idx = i;
            FrameLayout cell = new FrameLayout(this);
            View d = new View(this);
            d.setOnClickListener(v -> {
                sp.edit().putInt("color", idx).apply();
                refreshAll();
            });
            dots[i] = d;
            cell.addView(d, new FrameLayout.LayoutParams(dp(34), dp(34), Gravity.CENTER));
            dr.addView(cell, new LinearLayout.LayoutParams(0, dp(42), 1f));
        }
        c2.addView(dr);

        LinearLayout c3 = card("UKURAN");
        LinearLayout sr = hrow();
        sr.addView(seek(120, sp.getInt("size", 60) - 20, v -> {
            sp.edit().putInt("size", 20 + v).apply();
            refreshAll();
        }), new LinearLayout.LayoutParams(0, WRAP, 1f));
        sizeVal = text("", 13, TX, true);
        sizeVal.setGravity(Gravity.END);
        sr.addView(sizeVal, new LinearLayout.LayoutParams(dp(52), WRAP));
        c3.addView(sr);

        LinearLayout c4 = card("TRANSPARANSI");
        LinearLayout ar = hrow();
        ar.addView(seek(80, sp.getInt("alpha", 100) - 20, v -> {
            sp.edit().putInt("alpha", 20 + v).apply();
            refreshAll();
        }), new LinearLayout.LayoutParams(0, WRAP, 1f));
        alphaVal = text("", 13, TX, true);
        alphaVal.setGravity(Gravity.END);
        ar.addView(alphaVal, new LinearLayout.LayoutParams(dp(52), WRAP));
        c4.addView(ar);

        LinearLayout c5 = card("POSISI");
        LinearLayout pr = hrow();
        lockBtn = button("");
        lockBtn.setOnClickListener(v -> {
            sp.edit().putBoolean("locked", !sp.getBoolean("locked", true)).apply();
            refreshAll();
        });
        TextView center = button("Tengahkan");
        center.setOnClickListener(v -> sp.edit().putInt("x", 0).putInt("y", 0).apply());
        pr.addView(lockBtn, w1());
        pr.addView(center, w1());
        c5.addView(pr);
        c5.addView(text("Terbuka: seret crosshair di layar untuk geser posisi. "
                + "Terkunci: sentuhan tembus ke aplikasi di bawahnya.", 12, MU, false), lay(0, 4, 8, 0, 0));

        setContentView(sv);
        refreshAll();
        refreshStart();
    }

    @Override
    protected void onResume() {
        super.onResume();
        refreshStart();
    }

    private void refreshStart() {
        if (startBtn == null) {
            return;
        }
        if (OverlayService.running) {
            startBtn.setText("Berhenti");
            startBtn.setTextColor(TX);
            startBtn.setBackground(box(0x1AFFFFFF, 16, LINE));
        } else {
            startBtn.setText("Mulai crosshair");
            startBtn.setTextColor(0xFF14100A);
            GradientDrawable g = new GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT,
                    new int[]{A1, A2});
            g.setCornerRadius(dp(16));
            startBtn.setBackground(g);
        }
    }

    private void refreshAll() {
        int shape = sp.getInt("shape", 0);
        int ci = sp.getInt("color", 0);
        int size = sp.getInt("size", 60);
        int al = sp.getInt("alpha", 100);
        boolean locked = sp.getBoolean("locked", true);
        boolean img = sp.getBoolean("img", false);
        long iv = sp.getLong("imgv", 0);

        for (int i = 0; i < chips.length; i++) {
            boolean sel = i == shape && !img;
            chips[i].setBackground(box(sel ? 0x22FFB020 : 0x0DFFFFFF, 12, sel ? A1 : LINE));
            chips[i].setTextColor(sel ? A1 : TX);
        }
        for (int i = 0; i < dots.length; i++) {
            boolean sel = i == ci;
            GradientDrawable g = new GradientDrawable();
            g.setShape(GradientDrawable.OVAL);
            g.setColor(COLORS[i]);
            g.setStroke(dp(sel ? 3 : 1), sel ? TX : LINE);
            dots[i].setBackground(g);
        }
        sizeVal.setText(String.valueOf(size));
        alphaVal.setText(al + "%");
        if (locked) {
            lockBtn.setText("Terkunci");
            lockBtn.setTextColor(TX);
            lockBtn.setBackground(box(0x0DFFFFFF, 12, LINE));
        } else {
            lockBtn.setText("Terbuka");
            lockBtn.setTextColor(A1);
            lockBtn.setBackground(box(0x22FFB020, 12, A1));
        }
        imgNote.setText(img
                ? "Memakai gambar sendiri. Warna hanya berlaku untuk crosshair bawaan."
                : "Memakai crosshair bawaan. Pilih gambar PNG untuk memakai gambar sendiri.");

        if (img) {
            if (cached == null || cachedV != iv) {
                cached = CrosshairView.load(this);
                cachedV = iv;
            }
        } else {
            cached = null;
            cachedV = -1;
        }
        preview.shape = shape;
        preview.color = COLORS[ci];
        preview.alpha = al * 255 / 100;
        preview.sizePx = Math.min(dp(size), dp(120));
        preview.bmp = img ? cached : null;
        preview.invalidate();
    }

    private void toggleService() {
        Intent i = new Intent(this, OverlayService.class);
        if (OverlayService.running) {
            stopService(i);
            handler.postDelayed(this::refreshStart, 350);
            return;
        }
        if (Build.VERSION.SDK_INT >= 23 && !Settings.canDrawOverlays(this)) {
            Toast.makeText(this, "Izinkan 'Tampil di atas aplikasi lain', lalu kembali ke sini",
                    Toast.LENGTH_LONG).show();
            startActivity(new Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:" + getPackageName())));
            return;
        }
        if (Build.VERSION.SDK_INT >= 26) {
            startForegroundService(i);
        } else {
            startService(i);
        }
        handler.postDelayed(this::refreshStart, 450);
    }

    private void pickImage() {
        Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        i.addCategory(Intent.CATEGORY_OPENABLE);
        i.setType("image/*");
        startActivityForResult(i, REQ_IMG);
    }

    @Override
    protected void onActivityResult(int req, int res, Intent data) {
        super.onActivityResult(req, res, data);
        if (req != REQ_IMG || res != RESULT_OK || data == null || data.getData() == null) {
            return;
        }
        try {
            Uri u = data.getData();
            BitmapFactory.Options o = new BitmapFactory.Options();
            o.inJustDecodeBounds = true;
            InputStream a = getContentResolver().openInputStream(u);
            BitmapFactory.decodeStream(a, null, o);
            if (a != null) {
                a.close();
            }
            int ss = 1;
            while (o.outWidth / ss > 1024 || o.outHeight / ss > 1024) {
                ss *= 2;
            }
            BitmapFactory.Options o2 = new BitmapFactory.Options();
            o2.inSampleSize = ss;
            InputStream b = getContentResolver().openInputStream(u);
            Bitmap bm = BitmapFactory.decodeStream(b, null, o2);
            if (b != null) {
                b.close();
            }
            if (bm == null) {
                Toast.makeText(this, "Gambar tidak terbaca", Toast.LENGTH_SHORT).show();
                return;
                            }
            FileOutputStream fo = new FileOutputStream(new File(getFilesDir(), "crosshair.png"));
            bm.compress(Bitmap.CompressFormat.PNG, 100, fo);
            fo.close();
            sp.edit().putBoolean("img", true).putLong("imgv", System.currentTimeMillis()).apply();
            Toast.makeText(this, "Gambar dipasang", Toast.LENGTH_SHORT).show();
            refreshAll();
        } catch (Exception e) {
            Toast.makeText(this, "Gagal memuat gambar", Toast.LENGTH_SHORT).show();
        }
    }
}
JAVA

cat > "$DIR/OverlayService.java" <<'JAVA'
package com.demo.panelpengembang;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.pm.ServiceInfo;
import android.graphics.PixelFormat;
import android.os.Build;
import android.os.IBinder;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.WindowManager;

public class OverlayService extends Service {
    public static boolean running = false;

    private WindowManager wm;
    private CrosshairView v;
    private WindowManager.LayoutParams lp;
    private SharedPreferences sp;
    private SharedPreferences.OnSharedPreferenceChangeListener listener;
    private boolean added = false;
    private long lastImgv = -1;
    private boolean lastImg = false;

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        startAsForeground();
        if (v == null) {
            build();
        }
        running = true;
        return START_STICKY;
    }

    private int dp(int x) {
        return (int) (x * getResources().getDisplayMetrics().density);
    }

    private void startAsForeground() {
        String ch = "xh_ch";
        NotificationManager nm = (NotificationManager) getSystemService(NOTIFICATION_SERVICE);
        Notification.Builder b;
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(new NotificationChannel(ch, "Crosshair", NotificationManager.IMPORTANCE_LOW));
            b = new Notification.Builder(this, ch);
        } else {
            b = new Notification.Builder(this);
        }
        PendingIntent pi = PendingIntent.getActivity(this, 0,
                new Intent(this, MainActivity.class), PendingIntent.FLAG_IMMUTABLE);
        b.setContentTitle("Crosshair aktif")
                .setContentText("Ketuk untuk membuka pengaturan")
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentIntent(pi)
                .setOngoing(true);
        Notification n = b.build();
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(1, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE);
        } else {
            startForeground(1, n);
        }
    }

    private void build() {
        sp = getSharedPreferences("xh", MODE_PRIVATE);
        wm = (WindowManager) getSystemService(WINDOW_SERVICE);
        v = new CrosshairView(this);
        int type = Build.VERSION.SDK_INT >= 26
                ? WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                : WindowManager.LayoutParams.TYPE_PHONE;
        lp = new WindowManager.LayoutParams(dp(80), dp(80), type,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE
                        | WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN
                        | WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                PixelFormat.TRANSLUCENT);
        lp.gravity = Gravity.CENTER;
        apply();
        wm.addView(v, lp);
        added = true;

        v.setOnTouchListener(new View.OnTouchListener() {
            int sx, sy;
            float tx, ty;

            @Override
            public boolean onTouch(View view, MotionEvent e) {
                if (sp.getBoolean("locked", true)) {
                    return false;
                }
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
                        wm.updateViewLayout(v, lp);
                        return true;
                    case MotionEvent.ACTION_UP:
                        sp.edit().putInt("x", lp.x).putInt("y", lp.y).apply();
                        return true;
                }
                return false;
            }
        });

        listener = new SharedPreferences.OnSharedPreferenceChangeListener() {
            @Override
            public void onSharedPreferenceChanged(SharedPreferences s, String key) {
                apply();
            }
        };
        sp.registerOnSharedPreferenceChangeListener(listener);
    }

    private void apply() {
        if (v == null) {
            return;
        }
        int size = sp.getInt("size", 60);
        v.shape = sp.getInt("shape", 0);
        v.color = MainActivity.COLORS[sp.getInt("color", 0)];
        v.alpha = sp.getInt("alpha", 100) * 255 / 100;
        v.sizePx = dp(size);
        long iv = sp.getLong("imgv", 0);
        boolean img = sp.getBoolean("img", false);
        if (iv != lastImgv || img != lastImg) {
            v.bmp = img ? CrosshairView.load(this) : null;
            lastImgv = iv;
            lastImg = img;
        }
        int box = dp(size) + dp(16);
        lp.width = box;
        lp.height = box;
        lp.x = sp.getInt("x", 0);
        lp.y = sp.getInt("y", 0);
        if (sp.getBoolean("locked", true)) {
            lp.flags |= WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE;
        } else {
            lp.flags &= ~WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE;
        }
        v.invalidate();
        if (added) {
            wm.updateViewLayout(v, lp);
        }
    }

    @Override
    public void onDestroy() {
        if (sp != null && listener != null) {
            sp.unregisterOnSharedPreferenceChangeListener(listener);
        }
        if (v != null && added) {
            wm.removeView(v);
        }
        v = null;
        added = false;
        running = false;
        super.onDestroy();
    }
}
JAVA

cat > "$RES/drawable/ic_logo_bg.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path android:pathData="M0,0h108v108h-108z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:startX="54"
                android:startY="0"
                android:endX="54"
                android:endY="108"
                android:startColor="#1F2536"
                android:endColor="#090B10"
                android:type="linear" />
        </aapt:attr>
    </path>
</vector>
XML

cat > "$RES/drawable/ic_logo_fg.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#00000000"
        android:pathData="M54,54m-17,0a17,17 0 1,0 34,0a17,17 0 1,0 -34,0"
        android:strokeWidth="4"
        android:strokeLineCap="round">
        <aapt:attr name="android:strokeColor">
            <gradient
                android:startX="30"
                android:startY="30"
                android:endX="78"
                android:endY="78"
                android:startColor="#FFB020"
                android:endColor="#FF5A1F"
                android:type="linear" />
        </aapt:attr>
    </path>
    <path
        android:fillColor="#00000000"
        android:pathData="M54,23L54,31M54,77L54,85M23,54L31,54M77,54L85,54"
        android:strokeWidth="4"
        android:strokeLineCap="round">
        <aapt:attr name="android:strokeColor">
            <gradient
                android:startX="23"
                android:startY="23"
                android:endX="85"
                android:endY="85"
                android:startColor="#FFB020"
                android:endColor="#FF5A1F"
                android:type="linear" />
        </aapt:attr>
    </path>
    <path android:pathData="M54,54m-3.5,0a3.5,3.5 0 1,0 7,0a3.5,3.5 0 1,0 -7,0">
        <aapt:attr name="android:fillColor">
            <gradient
                android:startX="50"
                android:startY="50"
                android:endX="58"
                android:endY="58"
                android:startColor="#FFB020"
                android:endColor="#FF5A1F"
                android:type="linear" />
        </aapt:attr>
    </path>
</vector>
XML

for n in ic_launcher ic_launcher_round; do
cat > "$RES/mipmap-anydpi-v26/$n.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_logo_bg" />
    <foreground android:drawable="@drawable/ic_logo_fg" />
</adaptive-icon>
XML
done

python3 - <<'PY'
import re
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
           'android:value="crosshair_overlay" />\n'
           '        </service>\n'
           '    </application>')
    s = s.replace('<application', perms, 1)
    s = s.replace('</application>', svc, 1)
    open(p, 'w', encoding='utf-8').write(s)

q = 'android/app/src/main/res/values/strings.xml'
t = open(q, encoding='utf-8').read()
t = re.sub(r'(<string name="app_name">).*?(</string>)', r'\1Crosshair\2', t)
t = re.sub(r'(<string name="title_activity_main">).*?(</string>)', r'\1Crosshair\2', t)
open(q, 'w', encoding='utf-8').write(t)
print('Crosshair dipatch')
PY
    
