set -e
mkdir -p app/src/main/java/com/ajan app/src/main/res/xml app/src/main/assets

cat > settings.gradle <<'EOF'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositories { google(); mavenCentral() } }
include ':app'
EOF

cat > build.gradle <<'EOF'
plugins {
  id 'com.android.application' version '8.5.2' apply false
  id 'org.jetbrains.kotlin.android' version '1.9.24' apply false
}
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx2g
EOF

cat > app/build.gradle <<'EOF'
plugins {
  id 'com.android.application'
  id 'org.jetbrains.kotlin.android'
}
android {
  namespace 'com.ajan'
  compileSdk 34
  defaultConfig {
    applicationId 'com.ajan.atomic'
    minSdk 26
    targetSdk 34
    versionCode 2
    versionName '2.0'
  }
  compileOptions {
    sourceCompatibility JavaVersion.VERSION_17
    targetCompatibility JavaVersion.VERSION_17
  }
  kotlinOptions { jvmTarget = '17' }
}
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <uses-permission android:name="android.permission.INTERNET"/>
  <queries>
    <intent>
      <action android:name="android.intent.action.MAIN"/>
      <category android:name="android.intent.category.LAUNCHER"/>
    </intent>
  </queries>
  <application android:label="Atomic Jarvis" android:allowBackup="false"
      android:theme="@android:style/Theme.DeviceDefault.NoActionBar">
    <activity android:name=".MainActivity" android:exported="true"
        android:launchMode="singleTask"
        android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize|keyboardHidden"
        android:windowSoftInputMode="adjustResize">
      <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
      </intent-filter>
    </activity>
    <service android:name=".AgentService" android:exported="false"
        android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE">
      <intent-filter>
        <action android:name="android.accessibilityservice.AccessibilityService"/>
      </intent-filter>
      <meta-data android:name="android.accessibilityservice" android:resource="@xml/acc"/>
    </service>
  </application>
</manifest>
EOF

cat > app/src/main/res/xml/acc.xml <<'EOF'
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeWindowStateChanged"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:accessibilityFlags="flagReportViewIds|flagIncludeNotImportantViews|flagRetrieveInteractiveWindows"
    android:canRetrieveWindowContent="true"
    android:canPerformGestures="true"
    android:canTakeScreenshot="true"/>
EOF

cat > app/src/main/assets/index.html <<'EOF'
<!DOCTYPE html>
<html lang="tr"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>
*{box-sizing:border-box}
body{margin:0;padding:14px;background:#0b1120;color:#e2e8f0;font-family:sans-serif}
header{display:flex;justify-content:space-between;align-items:center}
h2{margin:6px 0}
#st{font-size:12px;padding:6px 10px;border-radius:20px;background:#1e293b}
nav,.row{display:flex;gap:8px}
input,textarea,select,button{width:100%;margin:5px 0;padding:13px;border-radius:12px;border:1px solid #334155;background:#111c33;color:#fff;font-size:15px}
button{background:#2563eb;border:0;font-weight:bold}
.gray{background:#1e293b}.red{background:#dc2626}.on{background:#2563eb}
section{display:none}section.show{display:block}
label{display:block;margin-top:10px;font-size:13px;color:#94a3b8}
.sw{display:flex;align-items:center;gap:10px;color:#e2e8f0}
.sw input{width:auto}
#qbox{display:none;border:2px solid #f59e0b;border-radius:14px;padding:10px;margin:8px 0}
pre{white-space:pre-wrap;word-break:break-word;background:#020617;padding:12px;border-radius:12px;height:260px;overflow:auto;font-size:12px}
</style></head><body>
<header><h2>⚛ Atomic Jarvis</h2><span id="st"></span></header>
<nav>
<button class="gray on" onclick="tab(0,this)">Görev</button>
<button class="gray" onclick="tab(1,this)">Ayarlar</button>
<button class="gray" onclick="tab(2,this)">Hafıza</button>
</nav>

<section class="show">
<div id="qbox"><b id="q"></b><input id="ans" placeholder="Cevabın"><button onclick="answer()">Gönder</button></div>
<textarea id="task" rows="4" placeholder="Uygulama, klasör ve dosya adını açıkça yaz"></textarea>
<button onclick="go()">▶ Başlat</button>
<div class="row">
<button class="gray" id="pb" onclick="Android.pause()">⏸ Duraklat</button>
<button class="red" onclick="Android.stop()">⏹ Durdur</button>
</div>
<label>Son görevler</label>
<select id="recent" onchange="if(this.value)$('task').value=this.value"></select>
<label>Canlı günlük</label>
<pre id="log"></pre>
<button class="gray" onclick="Android.copy($('log').textContent)">Günlüğü kopyala</button>
</section>

<section>
<button onclick="Android.openAccess()">Ekran iznini aç</button>
<label>OpenRouter API anahtarı</label><input id="key" type="password">
<label>Model (openrouter.ai/models)</label><input id="model">
<label>API adresi</label><input id="url">
<label>Yaratıcılık (0-1)</label><input id="temp" type="number" step="0.1">
<label>En fazla adım</label><input id="steps" type="number">
<label>Adım arası bekleme (ms)</label><input id="delay" type="number">
<label>Aynı hareketi en fazla kaç kez denesin</label><input id="loop" type="number">
<label>Her görevde uyacağı özel kurallar</label><textarea id="rules" rows="3"></textarea>
<label class="sw"><input id="ask" type="checkbox"> Silme/değiştirme öncesi bana sor</label>
<label class="sw"><input id="vision" type="checkbox"> Ekran görüntüsü gönder (görsel model, Android 11+)</label>
<label class="sw"><input id="top" type="checkbox"> Kontrol panelini üstte göster</label>
<button onclick="save();alert('Kaydedildi')">Kaydet</button>
<button class="gray" onclick="test()">Bağlantıyı test et</button>
</section>

<section>
<label>Jarvis'in öğrendiği notlar (düzenleyebilirsin)</label>
<textarea id="mem" rows="14"></textarea>
<button onclick="Android.setMemory($('mem').value);alert('Kaydedildi')">Hafızayı kaydet</button>
<button class="red" onclick="if(confirm('Hafıza silinsin mi?')){Android.setMemory('');$('mem').value=''}">Hafızayı temizle</button>
</section>

<script>
const $=id=>document.getElementById(id);
const defaults={url:'https://openrouter.ai/api/v1/chat/completions',model:'openrouter/auto',key:'',task:'',rules:'',temp:0.2,steps:60,delay:1200,loop:3,ask:true,vision:false,top:true,recent:[]};
const cfg=Object.assign({},defaults,JSON.parse(Android.load()));
const texts=['url','model','key','task','rules'],nums=['temp','steps','delay','loop'],checks=['ask','vision','top'];
texts.concat(nums).forEach(k=>$(k).value=cfg[k]);
checks.forEach(k=>$(k).checked=cfg[k]);
function recent(){
  $('recent').innerHTML='';
  ['Seç...'].concat(cfg.recent).forEach((t,i)=>$('recent').add(new Option(t,i?t:'')));
}
function read(){
  texts.forEach(k=>cfg[k]=$(k).value.trim());
  nums.forEach(k=>cfg[k]=Number($(k).value));
  checks.forEach(k=>cfg[k]=$(k).checked);
  return JSON.stringify(cfg);
}
function save(){Android.save(read())}
function go(){
  read();
  if(!cfg.key||!cfg.task){alert('API anahtarı (Ayarlar) ve görev gerekli');return}
  cfg.recent=[cfg.task].concat(cfg.recent.filter(t=>t!==cfg.task)).slice(0,10);
  recent();
  const e=Android.start(JSON.stringify(cfg));
  if(e)alert(e);
}
function test(){Android.test(read());tab(0,document.querySelector('nav button'))}
function tab(n,b){
  document.querySelectorAll('section').forEach((s,i)=>s.classList.toggle('show',i===n));
  document.querySelectorAll('nav button').forEach(x=>x.classList.toggle('on',x===b));
  if(n===2)$('mem').value=Android.memory();
}
function answer(){
  const a=$('ans').value.trim();
  if(!a)return;
  Android.reply(a);
  $('ans').value='';
}
setInterval(()=>{
  const s=JSON.parse(Android.state());
  $('st').textContent=!s.ready?'❌ İzin kapalı':s.paused?'⏸ Duraklatıldı':s.running?'🟢 Çalışıyor':'✅ Hazır';
  $('pb').textContent=s.paused?'▶ Devam':'⏸ Duraklat';
  $('qbox').style.display=s.question?'block':'none';
  $('q').textContent=s.question;
  const l=$('log');
  if(l.textContent!==s.log){l.textContent=s.log;l.scrollTop=l.scrollHeight}
},700);
recent();
</script></body></html>
EOF

cat > app/src/main/java/com/ajan/MainActivity.kt <<'EOF'
package com.ajan

import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebView
import org.json.JSONObject

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val web = WebView(this)
        web.settings.javaScriptEnabled = true
        web.webChromeClient = WebChromeClient()
        web.addJavascriptInterface(Bridge(), "Android")
        web.loadUrl("file:///android_asset/index.html")
        setContentView(web)
    }

    inner class Bridge {
        private val prefs get() = getSharedPreferences("cfg", Context.MODE_PRIVATE)

        @JavascriptInterface
        fun load(): String = prefs.getString("cfg", "{}") ?: "{}"

        @JavascriptInterface
        fun save(json: String) { prefs.edit().putString("cfg", json).apply() }

        @JavascriptInterface
        fun memory(): String = prefs.getString("memory", "") ?: ""

        @JavascriptInterface
        fun setMemory(text: String) { prefs.edit().putString("memory", text).apply() }

        @JavascriptInterface
        fun start(json: String): String {
            save(json)
            val s = AgentService.instance ?: return "Önce ekran iznini aç."
            s.startTask(JSONObject(json))
            return ""
        }

        @JavascriptInterface
        fun pause() { AgentService.instance?.togglePause() }

        @JavascriptInterface
        fun stop() { AgentService.instance?.stopTask() }

        @JavascriptInterface
        fun reply(text: String) { AgentService.reply = text }

        @JavascriptInterface
        fun test(json: String) {
            save(json)
            AgentService.log("🔌 Bağlantı deneniyor...")
            Thread {
                val msg = try {
                    "✅ Model cevap verdi: " +
                        Api.chat(JSONObject(json), "Kısa cevap ver.", "Merhaba de.", null).take(80)
                } catch (e: Exception) {
                    "❌ ${e.message}"
                }
                AgentService.log(msg)
            }.start()
        }

        @JavascriptInterface
        fun state(): String = JSONObject()
            .put("ready", AgentService.instance != null)
            .put("running", AgentService.running)
            .put("paused", AgentService.paused)
            .put("question", AgentService.question)
            .put("log", AgentService.logText())
            .toString()

        @JavascriptInterface
        fun openAccess() { startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)) }

        @JavascriptInterface
        fun copy(text: String) {
            runOnUiThread {
                val c = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                c.setPrimaryClip(ClipData.newPlainText("log", text))
            }
        }
    }
}
EOF

cat > app/src/main/java/com/ajan/Api.kt <<'EOF'
package com.ajan

import org.json.JSONArray
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

object Api {
    fun chat(cfg: JSONObject, system: String, user: String, image: String?): String {
        val content: Any = if (image == null) user else JSONArray()
            .put(JSONObject().put("type", "text").put("text", user))
            .put(JSONObject().put("type", "image_url")
                .put("image_url", JSONObject().put("url", "data:image/jpeg;base64,$image")))
        val body = JSONObject()
            .put("model", cfg.getString("model"))
            .put("temperature", cfg.optDouble("temp", 0.2))
            .put("messages", JSONArray()
                .put(JSONObject().put("role", "system").put("content", system))
                .put(JSONObject().put("role", "user").put("content", content)))
        val c = URL(cfg.getString("url")).openConnection() as HttpURLConnection
        c.requestMethod = "POST"
        c.doOutput = true
        c.connectTimeout = 30000
        c.readTimeout = 90000
        c.setRequestProperty("Authorization", "Bearer " + cfg.getString("key"))
        c.setRequestProperty("Content-Type", "application/json")
        c.outputStream.use { it.write(body.toString().toByteArray()) }
        val code = c.responseCode
        val stream = if (code < 300) c.inputStream else c.errorStream
        val res = stream?.bufferedReader()?.use { it.readText() } ?: ""
        if (code >= 300) throw Exception("API $code: ${res.take(300)}")
        return JSONObject(res).getJSONArray("choices").getJSONObject(0)
            .getJSONObject("message").getString("content")
    }

    fun parse(reply: String): JSONObject {
        val from = reply.indexOf('{')
        val to = reply.lastIndexOf('}')
        if (from < 0 || to < from) throw Exception("Model JSON vermedi: ${reply.take(150)}")
        return JSONObject(reply.substring(from, to + 1))
    }
}
EOF
#SON1
