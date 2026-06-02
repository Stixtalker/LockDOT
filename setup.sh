#!/bin/bash
# LockDot Setup Script
# Run this in GitHub Codespaces terminal to build the entire project
# Usage: bash setup.sh

echo "🔵 Setting up LockDot Android project..."

# ── Root build files ─────────────────────────────────────────────────────────

cat > build.gradle << 'EOF'
plugins {
    id 'com.android.application' version '8.2.0' apply false
    id 'org.jetbrains.kotlin.android' version '1.9.0' apply false
}
EOF

cat > settings.gradle << 'EOF'
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { google(); mavenCentral() }
}
rootProject.name = "LockDot"
include ':app'
EOF

cat > gradle.properties << 'EOF'
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF

# ── Directory structure ───────────────────────────────────────────────────────

mkdir -p app/src/main/java/com/lockdot/app/{service,ui,data}
mkdir -p app/src/main/res/{layout,drawable,values,xml}

# ── app/build.gradle ─────────────────────────────────────────────────────────

cat > app/build.gradle << 'EOF'
plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}
android {
    namespace 'com.lockdot.app'
    compileSdk 34
    defaultConfig {
        applicationId "com.lockdot.app"
        minSdk 26
        targetSdk 34
        versionCode 1
        versionName "1.0"
    }
    buildTypes {
        release {
            minifyEnabled false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
    buildFeatures { viewBinding true }
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
    kotlinOptions { jvmTarget = '1.8' }
}
dependencies {
    implementation 'androidx.core:core-ktx:1.12.0'
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'com.google.android.material:material:1.11.0'
    implementation 'androidx.constraintlayout:constraintlayout:2.1.4'
    implementation 'androidx.lifecycle:lifecycle-service:2.7.0'
    implementation 'androidx.preference:preference-ktx:1.2.1'
    implementation 'com.google.code.gson:gson:2.10.1'
}
EOF

touch app/proguard-rules.pro

# ── AndroidManifest.xml ───────────────────────────────────────────────────────

cat > app/src/main/AndroidManifest.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <application
        android:allowBackup="true"
        android:icon="@drawable/ic_dot"
        android:label="LockDot"
        android:roundIcon="@drawable/ic_dot"
        android:supportsRtl="true"
        android:theme="@style/Theme.LockDot">
        <activity android:name=".ui.MainActivity" android:exported="true" android:screenOrientation="portrait">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
        <activity android:name=".ui.ShopActivity" android:exported="false" android:screenOrientation="portrait" />
        <activity android:name=".ui.SettingsActivity" android:exported="false" android:screenOrientation="portrait" />
        <service android:name=".service.DotOverlayService" android:exported="false" android:foregroundServiceType="specialUse">
            <property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE" android:value="screenOverlay" />
        </service>
        <service android:name=".service.LockDotAccessibilityService" android:exported="true"
            android:label="LockDot Touch Block"
            android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE">
            <intent-filter>
                <action android:name="android.accessibilityservice.AccessibilityService" />
            </intent-filter>
            <meta-data android:name="android.accessibilityservice" android:resource="@xml/accessibility_service_config" />
        </service>
        <receiver android:name=".service.BootReceiver" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
            </intent-filter>
        </receiver>
    </application>
</manifest>
EOF

# ── Resources ─────────────────────────────────────────────────────────────────

cat > app/src/main/res/values/strings.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">LockDot</string>
    <string name="accessibility_description">LockDot uses accessibility to block touch input when the dot is locked to the screen edge.</string>
    <string name="overlay_permission_title">Overlay Permission Needed</string>
    <string name="overlay_permission_message">LockDot needs permission to draw over other apps. Please enable it on the next screen.</string>
    <string name="accessibility_permission_title">Accessibility Permission Needed</string>
    <string name="accessibility_permission_message">LockDot needs Accessibility access to block touch input when locked. Please enable LockDot in Accessibility settings.</string>
    <string name="service_notification_title">LockDot Active</string>
    <string name="service_notification_text">Tap to open · Drag dot to edge to lock screen</string>
    <string name="channel_name">LockDot Service</string>
    <string name="channel_description">Keeps the LockDot overlay running</string>
    <string name="dot_locked">Screen touch locked</string>
    <string name="dot_unlocked">Screen touch active</string>
    <string name="shop_title">Dot Shop</string>
    <string name="settings_title">Settings</string>
    <string name="pref_haptic">Haptic Feedback</string>
    <string name="pref_haptic_summary">Vibrate when locking and unlocking</string>
    <string name="pref_autohide">Auto-Hide Dot</string>
    <string name="pref_autohide_summary">Hide dot after a period of inactivity</string>
    <string name="pref_autohide_delay">Auto-Hide Delay</string>
    <string name="pref_show_on_wake">Show on Screen Wake</string>
    <string name="pref_show_on_wake_summary">Show dot when screen turns on</string>
    <string name="pref_start_on_boot">Start on Boot</string>
    <string name="pref_start_on_boot_summary">Automatically start LockDot when device boots</string>
    <string name="pref_dot_size">Dot Size</string>
</resources>
EOF

cat > app/src/main/res/values/colors.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="background_dark">#080C14</color>
    <color name="surface_dark">#0F1525</color>
    <color name="surface_card">#0A0F1E</color>
    <color name="accent_blue">#3C96FF</color>
    <color name="accent_blue_dim">#1A4A8A</color>
    <color name="text_primary">#FFFFFF</color>
    <color name="text_secondary">#80FFFFFF</color>
    <color name="text_dim">#40FFFFFF</color>
    <color name="locked_red">#FF6060</color>
    <color name="unlocked_green">#50FF90</color>
    <color name="divider">#0DFFFFFF</color>
    <color name="notification_icon_bg">#1A2035</color>
</resources>
EOF

cat > app/src/main/res/values/themes.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.LockDot" parent="Theme.MaterialComponents.DayNight.NoActionBar">
        <item name="colorPrimary">@color/accent_blue</item>
        <item name="colorPrimaryVariant">@color/accent_blue_dim</item>
        <item name="colorOnPrimary">@color/text_primary</item>
        <item name="colorSurface">@color/surface_dark</item>
        <item name="android:colorBackground">@color/background_dark</item>
        <item name="android:statusBarColor">@color/background_dark</item>
        <item name="android:navigationBarColor">@color/background_dark</item>
        <item name="android:windowLightStatusBar">false</item>
    </style>
    <style name="AlertDialog.Dark" parent="Theme.MaterialComponents.Dialog.Alert">
        <item name="colorSurface">@color/surface_dark</item>
        <item name="colorOnSurface">@color/text_primary</item>
        <item name="android:textColorPrimary">@color/text_primary</item>
        <item name="android:textColorSecondary">@color/text_secondary</item>
        <item name="buttonBarPositiveButtonStyle">@style/AlertButton</item>
        <item name="buttonBarNegativeButtonStyle">@style/AlertButton</item>
    </style>
    <style name="AlertButton" parent="Widget.MaterialComponents.Button.TextButton">
        <item name="android:textColor">@color/accent_blue</item>
    </style>
</resources>
EOF

cat > app/src/main/res/values/arrays.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string-array name="hide_delay_labels">
        <item>5 seconds</item>
        <item>10 seconds</item>
        <item>15 seconds</item>
        <item>30 seconds</item>
        <item>1 minute</item>
    </string-array>
    <string-array name="hide_delay_values">
        <item>5000</item>
        <item>10000</item>
        <item>15000</item>
        <item>30000</item>
        <item>60000</item>
    </string-array>
    <string-array name="dot_size_labels">
        <item>Small (44dp)</item>
        <item>Medium (56dp)</item>
        <item>Large (70dp)</item>
    </string-array>
    <string-array name="dot_size_values">
        <item>44</item>
        <item>56</item>
        <item>70</item>
    </string-array>
</resources>
EOF

cat > app/src/main/res/xml/accessibility_service_config.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service
    xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeAllMask"
    android:accessibilityFeedbackType="feedbackAllMask"
    android:accessibilityFlags="flagRequestFilterKeyEvents|flagRetrieveInteractiveWindows"
    android:canRetrieveWindowContent="false"
    android:description="@string/accessibility_description"
    android:notificationTimeout="100"
    android:settingsActivity=".ui.SettingsActivity" />
EOF

cat > app/src/main/res/xml/preferences.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<PreferenceScreen xmlns:app="http://schemas.android.com/apk/res-auto">
    <PreferenceCategory app:title="Behavior">
        <SwitchPreferenceCompat app:key="haptic_feedback" app:title="@string/pref_haptic" app:summary="@string/pref_haptic_summary" app:defaultValue="true" />
        <SwitchPreferenceCompat app:key="auto_hide" app:title="@string/pref_autohide" app:summary="@string/pref_autohide_summary" app:defaultValue="true" />
        <ListPreference app:key="auto_hide_delay" app:title="@string/pref_autohide_delay" app:entries="@array/hide_delay_labels" app:entryValues="@array/hide_delay_values" app:defaultValue="10000" app:dependency="auto_hide" />
        <SwitchPreferenceCompat app:key="show_on_wake" app:title="@string/pref_show_on_wake" app:summary="@string/pref_show_on_wake_summary" app:defaultValue="true" />
    </PreferenceCategory>
    <PreferenceCategory app:title="General">
        <SwitchPreferenceCompat app:key="start_on_boot" app:title="@string/pref_start_on_boot" app:summary="@string/pref_start_on_boot_summary" app:defaultValue="false" />
        <ListPreference app:key="dot_size_dp" app:title="@string/pref_dot_size" app:entries="@array/dot_size_labels" app:entryValues="@array/dot_size_values" app:defaultValue="56" />
    </PreferenceCategory>
</PreferenceScreen>
EOF

# ── Drawables ─────────────────────────────────────────────────────────────────

cat > app/src/main/res/drawable/ic_dot.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#0F1525" android:pathData="M0,0h108v108h-108z"/>
    <path android:fillColor="#B0B8C1" android:pathData="M54,24m-30,0a30,30,0,1,1,60,0a30,30,0,1,1,-60,0"/>
    <path android:fillColor="#FFFFFF" android:fillAlpha="0.25" android:pathData="M42,32 Q54,22 66,30 Q60,26 54,26 Q48,26 42,32Z"/>
</vector>
EOF

cat > app/src/main/res/drawable/ic_back.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <path android:fillColor="@android:color/transparent" android:pathData="M19,12H5" android:strokeWidth="2" android:strokeColor="#FFFFFF" android:strokeLineCap="round"/>
    <path android:fillColor="@android:color/transparent" android:pathData="M12,19l-7,-7 7,-7" android:strokeWidth="2" android:strokeColor="#FFFFFF" android:strokeLineCap="round" android:strokeLineJoin="round"/>
</vector>
EOF

cat > app/src/main/res/drawable/dot_active.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#50FF90"/>
</shape>
EOF

cat > app/src/main/res/drawable/dot_inactive.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="#40FFFFFF"/>
</shape>
EOF

cat > app/src/main/res/drawable/badge_seasonal.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#26FFA060"/>
    <corners android:radius="6dp"/>
</shape>
EOF

cat > app/src/main/res/drawable/badge_active.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#263C96FF"/>
    <corners android:radius="6dp"/>
</shape>
EOF

# ── Layouts ───────────────────────────────────────────────────────────────────

cat > app/src/main/res/layout/activity_main.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<androidx.constraintlayout.widget.ConstraintLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent" android:layout_height="match_parent"
    android:background="@color/background_dark">
    <TextView android:id="@+id/tvTitle"
        android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:text="LOCKDOT" android:textColor="@color/text_primary"
        android:textSize="32sp" android:letterSpacing="0.2"
        android:fontFamily="sans-serif-condensed" android:textStyle="bold"
        app:layout_constraintTop_toTopOf="parent"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent"
        android:layout_marginTop="80dp" />
    <TextView android:id="@+id/tvTagline"
        android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:text="SCREEN TOUCH LOCK" android:textColor="@color/text_dim"
        android:textSize="11sp" android:letterSpacing="0.3"
        app:layout_constraintTop_toBottomOf="@id/tvTitle"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent"
        android:layout_marginTop="6dp" />
    <View android:id="@+id/statusIndicator"
        android:layout_width="12dp" android:layout_height="12dp"
        android:background="@drawable/dot_inactive"
        app:layout_constraintTop_toBottomOf="@id/tvTagline"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent"
        android:layout_marginTop="40dp" />
    <TextView android:id="@+id/tvPermissionStatus"
        android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:textColor="@color/unlocked_green" android:textSize="12sp"
        android:fontFamily="monospace" android:letterSpacing="0.05"
        app:layout_constraintTop_toBottomOf="@id/statusIndicator"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent"
        android:layout_marginTop="16dp" />
    <com.google.android.material.button.MaterialButton
        android:id="@+id/btnToggleService"
        android:layout_width="240dp" android:layout_height="56dp"
        android:text="Start LockDot" android:textColor="@color/text_primary"
        android:textSize="14sp" android:letterSpacing="0.1"
        app:backgroundTint="@color/accent_blue_dim"
        app:cornerRadius="28dp"
        app:strokeColor="@color/accent_blue" app:strokeWidth="1dp"
        app:layout_constraintTop_toBottomOf="@id/tvPermissionStatus"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent"
        android:layout_marginTop="40dp" />
    <com.google.android.material.button.MaterialButton
        android:id="@+id/btnShop"
        style="@style/Widget.MaterialComponents.Button.OutlinedButton"
        android:layout_width="0dp" android:layout_height="52dp"
        android:text="✦  Shop" android:textColor="@color/text_secondary"
        app:strokeColor="@color/divider" app:cornerRadius="16dp"
        app:layout_constraintBottom_toBottomOf="parent"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toStartOf="@id/btnSettings"
        android:layout_marginStart="24dp" android:layout_marginEnd="8dp"
        android:layout_marginBottom="40dp" />
    <com.google.android.material.button.MaterialButton
        android:id="@+id/btnSettings"
        style="@style/Widget.MaterialComponents.Button.OutlinedButton"
        android:layout_width="0dp" android:layout_height="52dp"
        android:text="⚙  Settings" android:textColor="@color/text_secondary"
        app:strokeColor="@color/divider" app:cornerRadius="16dp"
        app:layout_constraintBottom_toBottomOf="parent"
        app:layout_constraintStart_toEndOf="@id/btnShop"
        app:layout_constraintEnd_toEndOf="parent"
        android:layout_marginEnd="24dp" android:layout_marginBottom="40dp" />
</androidx.constraintlayout.widget.ConstraintLayout>
EOF

cat > app/src/main/res/layout/activity_shop.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<androidx.coordinatorlayout.widget.CoordinatorLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent" android:layout_height="match_parent"
    android:background="@color/background_dark">
    <com.google.android.material.appbar.AppBarLayout
        android:layout_width="match_parent" android:layout_height="wrap_content"
        android:background="@color/surface_dark" app:elevation="0dp">
        <com.google.android.material.appbar.MaterialToolbar
            android:id="@+id/toolbar"
            android:layout_width="match_parent" android:layout_height="?attr/actionBarSize"
            android:title="DOT SHOP" app:titleTextColor="@color/text_primary"
            app:navigationIcon="@drawable/ic_back" app:navigationIconTint="@color/text_primary" />
    </com.google.android.material.appbar.AppBarLayout>
    <androidx.recyclerview.widget.RecyclerView
        android:id="@+id/recyclerView"
        android:layout_width="match_parent" android:layout_height="match_parent"
        android:padding="12dp" android:clipToPadding="false"
        app:layout_behavior="@string/appbar_scrolling_view_behavior" />
</androidx.coordinatorlayout.widget.CoordinatorLayout>
EOF

cat > app/src/main/res/layout/activity_settings.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<androidx.coordinatorlayout.widget.CoordinatorLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent" android:layout_height="match_parent"
    android:background="@color/background_dark">
    <com.google.android.material.appbar.AppBarLayout
        android:layout_width="match_parent" android:layout_height="wrap_content"
        android:background="@color/surface_dark" app:elevation="0dp">
        <com.google.android.material.appbar.MaterialToolbar
            android:id="@+id/toolbar"
            android:layout_width="match_parent" android:layout_height="?attr/actionBarSize"
            android:title="SETTINGS" app:titleTextColor="@color/text_primary"
            app:navigationIcon="@drawable/ic_back" app:navigationIconTint="@color/text_primary" />
    </com.google.android.material.appbar.AppBarLayout>
    <FrameLayout android:id="@+id/settingsContainer"
        android:layout_width="match_parent" android:layout_height="match_parent"
        app:layout_behavior="@string/appbar_scrolling_view_behavior" />
</androidx.coordinatorlayout.widget.CoordinatorLayout>
EOF

cat > app/src/main/res/layout/item_dot.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<androidx.cardview.widget.CardView
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent" android:layout_height="wrap_content"
    android:layout_margin="6dp"
    app:cardBackgroundColor="@color/surface_card"
    app:cardCornerRadius="16dp" app:cardElevation="0dp">
    <androidx.constraintlayout.widget.ConstraintLayout
        android:layout_width="match_parent" android:layout_height="wrap_content"
        android:padding="16dp">
        <TextView android:id="@+id/tvSeasonal"
            android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:text="SEASONAL" android:textSize="8sp" android:textColor="#FFA060"
            android:background="@drawable/badge_seasonal"
            android:paddingHorizontal="6dp" android:paddingVertical="2dp"
            android:fontFamily="monospace" android:visibility="gone"
            app:layout_constraintTop_toTopOf="parent" app:layout_constraintStart_toStartOf="parent" />
        <TextView android:id="@+id/tvActive"
            android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:text="ACTIVE" android:textSize="8sp" android:textColor="@color/accent_blue"
            android:background="@drawable/badge_active"
            android:paddingHorizontal="6dp" android:paddingVertical="2dp"
            android:fontFamily="monospace" android:visibility="gone"
            app:layout_constraintTop_toTopOf="parent" app:layout_constraintEnd_toEndOf="parent" />
        <com.lockdot.app.ui.DotView android:id="@+id/dotPreview"
            android:layout_width="64dp" android:layout_height="64dp"
            app:layout_constraintTop_toBottomOf="@id/tvSeasonal"
            app:layout_constraintStart_toStartOf="parent"
            app:layout_constraintEnd_toEndOf="parent"
            android:layout_marginTop="8dp" />
        <TextView android:id="@+id/tvDotName"
            android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:textColor="@color/text_primary" android:textSize="13sp"
            android:textStyle="bold" android:fontFamily="sans-serif-condensed"
            app:layout_constraintTop_toBottomOf="@id/dotPreview"
            app:layout_constraintStart_toStartOf="parent"
            app:layout_constraintEnd_toEndOf="parent"
            android:layout_marginTop="10dp" />
        <TextView android:id="@+id/tvDotPrice"
            android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:textColor="#FFA060" android:textSize="11sp" android:fontFamily="monospace"
            app:layout_constraintTop_toBottomOf="@id/tvDotName"
            app:layout_constraintStart_toStartOf="parent"
            app:layout_constraintEnd_toEndOf="parent"
            android:layout_marginTop="4dp" android:layout_marginBottom="4dp" />
    </androidx.constraintlayout.widget.ConstraintLayout>
</androidx.cardview.widget.CardView>
EOF

# ── Kotlin source files ───────────────────────────────────────────────────────

cat > app/src/main/java/com/lockdot/app/data/DotRepository.kt << 'EOF'
package com.lockdot.app.data
import android.content.Context
import android.content.SharedPreferences
import com.google.gson.Gson
import com.google.gson.reflect.TypeToken

data class DotConfig(
    val id: String, val name: String, val price: String,
    val isFree: Boolean = false, val isSeasonal: Boolean = false,
    val colorCenter: String, val colorMid: String,
    val colorEdge: String, val colorDark: String, val glowColor: String
)

object DotRepository {
    val ALL_DOTS = listOf(
        DotConfig("default","Metallic","Free",isFree=true,colorCenter="#D0D8E0",colorMid="#B0B8C1",colorEdge="#6C7A89",colorDark="#8A9BB0",glowColor="#A0B0C0"),
        DotConfig("gold","Gold","\$0.99",colorCenter="#FFE9A0",colorMid="#F7D774",colorEdge="#C9942A",colorDark="#B8821E",glowColor="#F0C030"),
        DotConfig("obsidian","Obsidian","\$0.99",colorCenter="#5A5A6A",colorMid="#3A3A4A",colorEdge="#1A1A2A",colorDark="#0F0F1F",glowColor="#6060C0"),
        DotConfig("ruby","Ruby","\$0.99",colorCenter="#FF9999",colorMid="#FF6B6B",colorEdge="#C0392B",colorDark="#922B21",glowColor="#FF3030"),
        DotConfig("aurora","Aurora","\$1.99",colorCenter="#A8EDEA",colorMid="#43E97B",colorEdge="#38F9D7",colorDark="#1FA2FF",glowColor="#30FFAA"),
        DotConfig("void","Void","\$1.99",colorCenter="#302B63",colorMid="#0F0C29",colorEdge="#24243E",colorDark="#6A3093",glowColor="#9040FF"),
        DotConfig("halloween","Halloween","\$0.49",isSeasonal=true,colorCenter="#FF9900",colorMid="#FF6B00",colorEdge="#1A0500",colorDark="#2D0000",glowColor="#FF6600"),
        DotConfig("xmas","Christmas","\$0.49",isSeasonal=true,colorCenter="#E74C3C",colorMid="#C0392B",colorEdge="#27AE60",colorDark="#1A3A1A",glowColor="#FF2020")
    )
    private const val PREFS_NAME = "lockdot_prefs"
    private const val KEY_OWNED = "owned_dots"
    private const val KEY_ACTIVE = "active_dot"
    private fun prefs(context: Context): SharedPreferences = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    fun getOwnedDotIds(context: Context): Set<String> {
        val json = prefs(context).getString(KEY_OWNED, null) ?: return setOf("default")
        val type = object : TypeToken<Set<String>>() {}.type
        return Gson().fromJson(json, type) ?: setOf("default")
    }
    fun addOwnedDot(context: Context, dotId: String) {
        val current = getOwnedDotIds(context).toMutableSet()
        current.add(dotId)
        prefs(context).edit().putString(KEY_OWNED, Gson().toJson(current)).apply()
    }
    fun getActiveDotId(context: Context): String = prefs(context).getString(KEY_ACTIVE, "default") ?: "default"
    fun setActiveDotId(context: Context, dotId: String) = prefs(context).edit().putString(KEY_ACTIVE, dotId).apply()
    fun getActiveDot(context: Context): DotConfig = ALL_DOTS.find { it.id == getActiveDotId(context) } ?: ALL_DOTS.first()
    fun isDotOwned(context: Context, dotId: String): Boolean = ALL_DOTS.find { it.id == dotId }?.isFree == true || dotId in getOwnedDotIds(context)
}
EOF

cat > app/src/main/java/com/lockdot/app/data/AppPreferences.kt << 'EOF'
package com.lockdot.app.data
import android.content.Context

object AppPreferences {
    private const val PREFS = "lockdot_settings"
    private fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    var Context.hapticFeedback: Boolean
        get() = prefs(this).getBoolean("haptic_feedback", true)
        set(v) { prefs(this).edit().putBoolean("haptic_feedback", v).apply() }
    var Context.autoHide: Boolean
        get() = prefs(this).getBoolean("auto_hide", true)
        set(v) { prefs(this).edit().putBoolean("auto_hide", v).apply() }
    var Context.autoHideDelayMs: Long
        get() = prefs(this).getLong("auto_hide_delay_ms", 10_000L)
        set(v) { prefs(this).edit().putLong("auto_hide_delay_ms", v).apply() }
    var Context.showOnWake: Boolean
        get() = prefs(this).getBoolean("show_on_wake", true)
        set(v) { prefs(this).edit().putBoolean("show_on_wake", v).apply() }
    var Context.startOnBoot: Boolean
        get() = prefs(this).getBoolean("start_on_boot", false)
        set(v) { prefs(this).edit().putBoolean("start_on_boot", v).apply() }
    var Context.dotSizeDp: Int
        get() = prefs(this).getInt("dot_size_dp", 56)
        set(v) { prefs(this).edit().putInt("dot_size_dp", v).apply() }
}
EOF

cat > app/src/main/java/com/lockdot/app/ui/DotView.kt << 'EOF'
package com.lockdot.app.ui
import android.content.Context
import android.graphics.*
import android.util.AttributeSet
import android.view.View
import com.lockdot.app.data.DotConfig
import com.lockdot.app.data.DotRepository
import kotlin.math.min

class DotView @JvmOverloads constructor(context: Context, attrs: AttributeSet? = null) : View(context, attrs) {
    private var dotConfig: DotConfig = DotRepository.getActiveDot(context)
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val highlightPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    fun setDot(config: DotConfig) { dotConfig = config; invalidate() }
    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val cx = width / 2f; val cy = height / 2f; val radius = min(cx, cy) * 0.82f
        val glowColor = Color.parseColor(dotConfig.glowColor)
        glowPaint.shader = RadialGradient(cx, cy, radius * 1.4f, intArrayOf(glowColor and 0x00FFFFFF or 0x40000000.toInt(), Color.TRANSPARENT), null, Shader.TileMode.CLAMP)
        glowPaint.maskFilter = BlurMaskFilter(radius * 0.5f, BlurMaskFilter.Blur.NORMAL)
        canvas.drawCircle(cx, cy, radius * 1.3f, glowPaint)
        paint.shader = RadialGradient(cx - radius * 0.3f, cy - radius * 0.3f, radius * 1.1f,
            intArrayOf(Color.parseColor(dotConfig.colorCenter), Color.parseColor(dotConfig.colorMid), Color.parseColor(dotConfig.colorEdge), Color.parseColor(dotConfig.colorDark)),
            floatArrayOf(0f, 0.35f, 0.75f, 1f), Shader.TileMode.CLAMP)
        canvas.drawCircle(cx, cy, radius, paint)
        highlightPaint.shader = RadialGradient(cx - radius * 0.25f, cy - radius * 0.28f, radius * 0.35f, intArrayOf(0x55FFFFFF, 0x00FFFFFF), null, Shader.TileMode.CLAMP)
        canvas.save(); canvas.rotate(-30f, cx - radius * 0.25f, cy - radius * 0.28f)
        canvas.drawOval(cx - radius * 0.5f, cy - radius * 0.52f, cx - radius * 0.0f, cy - radius * 0.28f, highlightPaint)
        canvas.restore()
    }
}
EOF

cat > app/src/main/java/com/lockdot/app/service/LockDotAccessibilityService.kt << 'EOF'
package com.lockdot.app.service
import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.view.KeyEvent
import android.view.accessibility.AccessibilityEvent

class LockDotAccessibilityService : AccessibilityService() {
    override fun onServiceConnected() {
        serviceInfo = serviceInfo.apply {
            flags = flags or AccessibilityServiceInfo.FLAG_REQUEST_FILTER_KEY_EVENTS or AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS
            eventTypes = AccessibilityEvent.TYPES_ALL_MASK
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
        }
    }
    override fun onKeyEvent(event: KeyEvent): Boolean {
        if (event.keyCode == KeyEvent.KEYCODE_POWER) return false
        return DotOverlayService.isScreenLocked
    }
    override fun onAccessibilityEvent(event: AccessibilityEvent) {}
    override fun onInterrupt() {}
}
EOF

cat > app/src/main/java/com/lockdot/app/service/BootReceiver.kt << 'EOF'
package com.lockdot.app.service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.lockdot.app.data.AppPreferences.startOnBoot

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED && context.startOnBoot) {
            context.startForegroundService(Intent(context, DotOverlayService::class.java))
        }
    }
}
EOF

cat > app/src/main/java/com/lockdot/app/service/DotOverlayService.kt << 'EOF'
package com.lockdot.app.service
import android.app.*
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.*
import android.view.*
import android.view.animation.DecelerateInterpolator
import android.widget.Toast
import androidx.core.app.NotificationCompat
import com.lockdot.app.R
import com.lockdot.app.data.AppPreferences.autoHide
import com.lockdot.app.data.AppPreferences.autoHideDelayMs
import com.lockdot.app.data.AppPreferences.dotSizeDp
import com.lockdot.app.data.AppPreferences.hapticFeedback
import com.lockdot.app.data.DotRepository
import com.lockdot.app.ui.DotView
import com.lockdot.app.ui.MainActivity

class DotOverlayService : Service() {
    companion object {
        const val CHANNEL_ID = "lockdot_channel"
        const val NOTIF_ID = 1
        @Volatile var isScreenLocked = false
    }
    private lateinit var windowManager: WindowManager
    private lateinit var dotView: DotView
    private lateinit var dotParams: WindowManager.LayoutParams
    private val handler = Handler(Looper.getMainLooper())
    private var hideRunnable: Runnable? = null
    private var screenW = 0; private var screenH = 0; private var dotSizePx = 0
    private var isLocked = false; private var isDragging = false
    private var lastTouchX = 0f; private var lastTouchY = 0f
    private var dotStartX = 0; private var dotStartY = 0

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        createNotificationChannel()
        startForeground(NOTIF_ID, buildNotification(false))
        setupDot()
    }
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        dotView.setDot(DotRepository.getActiveDot(this)); return START_STICKY
    }
    private fun setupDot() {
        val size = android.graphics.Point()
        @Suppress("DEPRECATION") windowManager.defaultDisplay.getSize(size)
        screenW = size.x; screenH = size.y
        dotSizePx = (dotSizeDp * resources.displayMetrics.density).toInt()
        dotView = DotView(this).apply { setDot(DotRepository.getActiveDot(this@DotOverlayService)) }
        dotParams = WindowManager.LayoutParams(dotSizePx, dotSizePx,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT).apply {
            gravity = Gravity.TOP or Gravity.START
            x = screenW / 2 - dotSizePx / 2; y = screenH / 2 - dotSizePx / 2
        }
        windowManager.addView(dotView, dotParams)
        scheduleHide(); setupTouchListener()
    }
    private fun setupTouchListener() {
        dotView.setOnTouchListener { _, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> { isDragging=true; cancelHide(); showDot(); lastTouchX=event.rawX; lastTouchY=event.rawY; dotStartX=dotParams.x; dotStartY=dotParams.y; true }
                MotionEvent.ACTION_MOVE -> { dotParams.x=dotStartX+(event.rawX-lastTouchX).toInt(); dotParams.y=dotStartY+(event.rawY-lastTouchY).toInt(); windowManager.updateViewLayout(dotView,dotParams); true }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    isDragging=false
                    val edge = detectEdge(dotParams.x, dotParams.y)
                    if (edge != null) { snapToEdge(edge); setLocked(true) }
                    else { if (isLocked) setLocked(false); scheduleHide() }
                    true
                }
                else -> false
            }
        }
    }
    private fun detectEdge(x: Int, y: Int): Edge? {
        val t = (80 * resources.displayMetrics.density).toInt()
        return when { x < t -> Edge.LEFT; x + dotSizePx > screenW - t -> Edge.RIGHT; y < t -> Edge.TOP; y + dotSizePx > screenH - t -> Edge.BOTTOM; else -> null }
    }
    enum class Edge { LEFT, RIGHT, TOP, BOTTOM }
    private fun snapToEdge(edge: Edge) {
        val peek = (dotSizePx * 0.38f).toInt()
        val tx = when(edge) { Edge.LEFT -> -dotSizePx+peek; Edge.RIGHT -> screenW-peek; else -> dotParams.x }
        val ty = when(edge) { Edge.TOP -> -dotSizePx+peek; Edge.BOTTOM -> screenH-peek; else -> dotParams.y }
        val sx = dotParams.x; val sy = dotParams.y
        android.animation.ValueAnimator.ofFloat(0f,1f).apply {
            duration=200; interpolator=DecelerateInterpolator()
            addUpdateListener { f -> dotParams.x=(sx+(tx-sx)*f.animatedFraction).toInt(); dotParams.y=(sy+(ty-sy)*f.animatedFraction).toInt(); windowManager.updateViewLayout(dotView,dotParams) }
            start()
        }
    }
    private fun setLocked(locked: Boolean) {
        isLocked=locked; isScreenLocked=locked
        (getSystemService(NOTIFICATION_SERVICE) as NotificationManager).notify(NOTIF_ID, buildNotification(locked))
        if (hapticFeedback) {
            val v = getSystemService(VIBRATOR_SERVICE) as Vibrator
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                v.vibrate(VibrationEffect.createOneShot(if(locked) 60L else 30L, if(locked) VibrationEffect.DEFAULT_AMPLITUDE else 80))
        }
        Toast.makeText(this, if(locked) getString(R.string.dot_locked) else getString(R.string.dot_unlocked), Toast.LENGTH_SHORT).show()
        if (!locked) scheduleHide()
    }
    private fun showDot() { dotView.animate().alpha(1f).setDuration(150).start() }
    private fun hideDot() { if (!isLocked && !isDragging) dotView.animate().alpha(0f).setDuration(800).start() }
    private fun scheduleHide() { cancelHide(); if (!autoHide) return; hideRunnable = Runnable { hideDot() }; handler.postDelayed(hideRunnable!!, autoHideDelayMs) }
    private fun cancelHide() { hideRunnable?.let { handler.removeCallbacks(it) }; hideRunnable = null }
    private fun buildNotification(locked: Boolean): Notification {
        val pi = PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(getString(R.string.service_notification_title))
            .setContentText(if(locked) "🔴 Screen locked — touch the dot to unlock" else getString(R.string.service_notification_text))
            .setSmallIcon(R.drawable.ic_dot).setContentIntent(pi).setOngoing(true).setSilent(true).build()
    }
    private fun createNotificationChannel() {
        val ch = NotificationChannel(CHANNEL_ID, getString(R.string.channel_name), NotificationManager.IMPORTANCE_LOW).apply { description = getString(R.string.channel_description) }
        (getSystemService(NOTIFICATION_SERVICE) as NotificationManager).createNotificationChannel(ch)
    }
    override fun onDestroy() { super.onDestroy(); cancelHide(); if (::dotView.isInitialized) windowManager.removeView(dotView); isScreenLocked = false }
    override fun onBind(intent: Intent?) = null
}
EOF

cat > app/src/main/java/com/lockdot/app/ui/MainActivity.kt << 'EOF'
package com.lockdot.app.ui
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import com.lockdot.app.R
import com.lockdot.app.databinding.ActivityMainBinding
import com.lockdot.app.service.DotOverlayService

class MainActivity : AppCompatActivity() {
    private lateinit var binding: ActivityMainBinding
    private var serviceRunning = false
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)
        binding.btnToggleService.setOnClickListener { if (serviceRunning) stopDotService() else checkPermissionsAndStart() }
        binding.btnShop.setOnClickListener { startActivity(Intent(this, ShopActivity::class.java)) }
        binding.btnSettings.setOnClickListener { startActivity(Intent(this, SettingsActivity::class.java)) }
    }
    override fun onResume() { super.onResume(); updateUI() }
    private fun updateUI() {
        val overlayOk = Settings.canDrawOverlays(this)
        val accessibilityOk = isAccessibilityEnabled()
        binding.tvPermissionStatus.text = when { !overlayOk -> "⚠ Overlay permission needed"; !accessibilityOk -> "⚠ Accessibility permission needed"; else -> "✓ All permissions granted" }
        binding.tvPermissionStatus.setTextColor(if (overlayOk && accessibilityOk) getColor(R.color.unlocked_green) else getColor(R.color.locked_red))
        binding.btnToggleService.text = if (serviceRunning) "Stop LockDot" else "Start LockDot"
        binding.statusIndicator.setBackgroundResource(if (serviceRunning) R.drawable.dot_active else R.drawable.dot_inactive)
    }
    private fun checkPermissionsAndStart() {
        when { !Settings.canDrawOverlays(this) -> showOverlayDialog(); !isAccessibilityEnabled() -> showAccessibilityDialog(); else -> startDotService() }
    }
    private fun startDotService() { startForegroundService(Intent(this, DotOverlayService::class.java)); serviceRunning = true; updateUI() }
    private fun stopDotService() { stopService(Intent(this, DotOverlayService::class.java)); serviceRunning = false; updateUI() }
    private fun isAccessibilityEnabled(): Boolean {
        val service = "${packageName}/${DotOverlayService::class.java.canonicalName}"
        return (Settings.Secure.getString(contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES) ?: "").contains(service)
    }
    private fun showOverlayDialog() {
        AlertDialog.Builder(this, R.style.AlertDialog_Dark).setTitle(getString(R.string.overlay_permission_title)).setMessage(getString(R.string.overlay_permission_message))
            .setPositiveButton("Open Settings") { _,_ -> startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName"))) }.setNegativeButton("Cancel",null).show()
    }
    private fun showAccessibilityDialog() {
        AlertDialog.Builder(this, R.style.AlertDialog_Dark).setTitle(getString(R.string.accessibility_permission_title)).setMessage(getString(R.string.accessibility_permission_message))
            .setPositiveButton("Open Settings") { _,_ -> startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)) }.setNegativeButton("Cancel",null).show()
    }
}
EOF

cat > app/src/main/java/com/lockdot/app/ui/ShopActivity.kt << 'EOF'
package com.lockdot.app.ui
import android.os.Bundle
import android.view.*
import android.widget.TextView
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.recyclerview.widget.GridLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.lockdot.app.R
import com.lockdot.app.data.DotConfig
import com.lockdot.app.data.DotRepository
import com.lockdot.app.databinding.ActivityShopBinding

class ShopActivity : AppCompatActivity() {
    private lateinit var binding: ActivityShopBinding
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityShopBinding.inflate(layoutInflater); setContentView(binding.root)
        binding.toolbar.setNavigationOnClickListener { finish() }
        binding.recyclerView.layoutManager = GridLayoutManager(this, 2)
        binding.recyclerView.adapter = DotAdapter(DotRepository.ALL_DOTS, DotRepository.getActiveDotId(this), DotRepository.getOwnedDotIds(this)) { handleDotTap(it) }
    }
    private fun handleDotTap(dot: DotConfig) {
        if (DotRepository.isDotOwned(this, dot.id)) { DotRepository.setActiveDotId(this, dot.id); finish() }
        else AlertDialog.Builder(this, R.style.AlertDialog_Dark).setTitle("Get ${dot.name}").setMessage("Purchase ${dot.name} for ${dot.price}?")
            .setPositiveButton("Buy") { _,_ -> DotRepository.addOwnedDot(this, dot.id); DotRepository.setActiveDotId(this, dot.id); finish() }
            .setNegativeButton("Cancel", null).show()
    }
    inner class DotAdapter(private val dots: List<DotConfig>, private val activeDotId: String, private val ownedIds: Set<String>, private val onClick: (DotConfig) -> Unit) : RecyclerView.Adapter<DotAdapter.VH>() {
        inner class VH(v: View) : RecyclerView.ViewHolder(v) {
            val dotView: DotView = v.findViewById(R.id.dotPreview)
            val tvName: TextView = v.findViewById(R.id.tvDotName)
            val tvPrice: TextView = v.findViewById(R.id.tvDotPrice)
            val tvActive: TextView = v.findViewById(R.id.tvActive)
            val tvSeasonal: TextView = v.findViewById(R.id.tvSeasonal)
        }
        override fun onCreateViewHolder(parent: ViewGroup, vt: Int) = VH(LayoutInflater.from(parent.context).inflate(R.layout.item_dot, parent, false))
        override fun onBindViewHolder(h: VH, pos: Int) {
            val dot = dots[pos]; val isOwned = dot.isFree || dot.id in ownedIds
            h.dotView.setDot(dot); h.tvName.text = dot.name
            h.tvPrice.text = if (isOwned) "OWNED" else dot.price
            h.tvActive.visibility = if (dot.id == activeDotId) View.VISIBLE else View.GONE
            h.tvSeasonal.visibility = if (dot.isSeasonal) View.VISIBLE else View.GONE
            h.itemView.setOnClickListener { onClick(dot) }
        }
        override fun getItemCount() = dots.size
    }
}
EOF

cat > app/src/main/java/com/lockdot/app/ui/SettingsActivity.kt << 'EOF'
package com.lockdot.app.ui
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import androidx.preference.*
import com.lockdot.app.R
import com.lockdot.app.databinding.ActivitySettingsBinding

class SettingsActivity : AppCompatActivity() {
    private lateinit var binding: ActivitySettingsBinding
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivitySettingsBinding.inflate(layoutInflater); setContentView(binding.root)
        binding.toolbar.setNavigationOnClickListener { finish() }
        supportFragmentManager.beginTransaction().replace(R.id.settingsContainer, SettingsFragment()).commit()
    }
    class SettingsFragment : PreferenceFragmentCompat() {
        override fun onCreatePreferences(savedInstanceState: Bundle?, rootKey: String?) { setPreferencesFromResource(R.xml.preferences, rootKey) }
    }
}
EOF

# ── Gradle wrapper ────────────────────────────────────────────────────────────

mkdir -p gradle/wrapper
cat > gradle/wrapper/gradle-wrapper.properties << 'EOF'
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.2-bin.zip
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
EOF

curl -sL https://raw.githubusercontent.com/gradle/gradle/v8.2.0/gradle/wrapper/gradle-wrapper.jar \
  -o gradle/wrapper/gradle-wrapper.jar 2>/dev/null || echo "Note: gradle-wrapper.jar not downloaded (needs manual step)"

cat > gradlew << 'GRADLEW'
#!/bin/sh
exec java -jar "$(dirname "$0")/gradle/wrapper/gradle-wrapper.jar" "$@"
GRADLEW
chmod +x gradlew

echo ""
echo "✅ LockDot project created!"
echo ""
echo "Next step — build the APK by running:"
echo "  ./gradlew assembleDebug"
echo ""
echo "Your APK will be at:"
echo "  app/build/outputs/apk/debug/app-debug.apk"
