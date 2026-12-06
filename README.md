# ZPing Releases

[**English**](#english) | [**فارسی**](#فارسی) | [**Русский**](#русский)

---

## English

### Overview

**ZPing** is a low-latency gaming accelerator and VPN designed to reduce ping, eliminate packet loss, and stabilize your connection for online gaming. Using a global network of relay servers, ZPing routes your game traffic through optimized paths, giving you a competitive edge with lower latency and smoother gameplay.

### Key Features

- **TUN & Proxy Modes** — Full system-wide TUN virtual network adapter for games that don't support proxy, plus SOCKS5/HTTP proxy mode for applications that do
- **Auto Dual-Server Failover** — Automatically switches to a backup relay server if the primary fails, ensuring zero-downtime gaming sessions
- **Static Port Lanes** — Allocates 3-5 fixed UDP ports (27000-30000) at connect time and keeps every lane alive, with no mid-session port hopping
- **Per-Game Routing** — Route only selected games through the accelerator while keeping other traffic on your normal connection
- **Cross-Platform** — Windows, Android, and Linux support
- **Zero-Logging** — No traffic logs, no user activity tracking, privacy-first architecture

### Download

Get the latest installers from [GitHub Releases](https://github.com/IronWall-Systems/zping-releases/releases/latest):

| Platform | Files |
|----------|-------|
| **Windows** | `ZPing_*_x64-setup.exe` (NSIS installer)<br>`ZPing_*_x64_en-US.msi` (MSI installer) |
| **Android** | `ZPing-0.1.11-android-unsigned.apk` (Universal release APK, unsigned — requires signing before Play Store sideload/install) |

> **Note:** Replace `*` with the version number (e.g., `0.1.11`). Always verify SHA256 checksums from `SHA256SUMS.txt` in the release assets.

### Installation & Usage

#### Windows

1. **Download** the latest `.exe` or `.msi` from [Releases](https://github.com/IronWall-Systems/zping-releases/releases/latest)
2. **Run as Administrator** (required for TUN adapter installation)
3. **Follow the installer** — it will install the TUN driver and ZPing service
4. **Launch ZPing** from Start Menu
5. **Sign in** or create an account
6. **Select a game** from the list or add a custom executable
7. **Choose a relay region** (Germany, France, Turkey) or let Auto-Select pick the best
8. **Click Connect** — your game traffic now routes through the optimized path

**TUN Mode** (default): Works with all games, requires Administrator.
**Proxy Mode**: Configure your game/app to use `127.0.0.1:1080` (SOCKS5) or `127.0.0.1:8080` (HTTP).

#### Android

1. **Download** the APK from [Releases](https://github.com/IronWall-Systems/zping-releases/releases/latest)
2. **Enable** "Install unknown apps" for your browser/file manager
3. **Install** the APK
4. **Open ZPing**, grant VPN permission when prompted
5. **Sign in** and select your games
6. **Tap Connect** to start acceleration

---

## فارسی

### بررسی کلی

**پینگ‌لس (ZPing)** یک شتاب‌دهنده بازی با تأخیر پایین و VPN است که برای کاهش پینگ، از بین بردن Packet Loss و ثبات‌یابی اتصال در بازی‌های آنلاین طراحی شده. با استفاده از یک شبکه جهانی از سرورهای رله (Relay)، پینگ‌لس ترافیک بازی شما را از طریق مسیرهای بهینه هدایت می‌کند تا با تأخیر کمتر و بازی‌سازی روان‌تر، مزیت رقابتی داشته باشید.

### ویژگی‌های کلیدی

- **حالت‌های TUN و Proxy** — کارت شبکه مجازی TUN برای بازی‌هایی که از Proxy پشتیبانی نمی‌کنند، به علاوه حالت SOCKS5/HTTP Proxy برای برنامه‌هایی که پشتیبانی می‌کنند
- **فیل‌اوور (Failover) خودکار دو سروره** — به‌صورت خودکار در صورت خرابی سرور اصلی به سرور پشتیبان سوئیچ می‌کند تا جلسات بازی بدون وقفه باقی بمانند
- **پرش پورت پویا (Static Port Lanes)** — چرخش پورت‌های UDP به‌صورت پویا برای عبور از محدودیت‌های پورت-محور (Throttling) و فایروال
- **مسیریابی جداگانه برای هر بازی** — فقط بازی‌های انتخاب‌شده از طریق شتاب‌دهنده مسیریابی می‌شوند، ترافیک دیگر روی اتصال عادی باقی می‌ماند
- **چندپلتفرمی** — پشتیبانی از ویندوز، اندروید و لینوکس
- **بدون لاگ (Zero-Logging)** — هیچ‌گونه لاگ ترافیک یا ردیابی فعالیت کاربر، معماری متمرکز بر حریم خصوصی

### دانلود

نصب‌کننده‌های آخرین نسخه را از [GitHub Releases](https://github.com/IronWall-Systems/zping-releases/releases/latest) دریافت کنید:

| پلتفرم | فایل‌ها |
|---------|--------|
| **ویندوز** | `ZPing_*_x64-setup.exe` (نصب‌کننده NSIS)<br>`ZPing_*_x64_en-US.msi` (نصب‌کننده MSI) |
| **اندروید** | `app-universal-release.apk` (APK جهانی، برای انتشار در پلی‌استور نیاز به امضا دارد) |

> **نوت:** به جای `*` شماره نسخه را قرار دهید (مثلاً `0.1.11`). همیشه checksum SHA256 را از فایل `SHA256SUMS.txt` در Assets ریلیز تأیید کنید.

### نصب و راه‌اندازی

#### ویندوز

1. **دانلود** جدیدترین `.exe` یا `.msi` از [Releases](https://github.com/IronWall-Systems/zping-releases/releases/latest)
2. **اجرای به عنوان Administrator** (ضروری برای نصب آداپتور TUN)
3. **دنبال کردن نصب‌کننده** — درایور TUN و سرویس ZPing نصب می‌شود
4. **اجرای ZPing** از منوی استارت
5. **ورود به حساب** یا ثبت‌نام
6. **انتخاب بازی** از لیست یا افزودن اجراکننده سفارشی
7. **انتخاب ناحیه رله** (آلمان، فرانسه، ترکیه) یا استفاده از انتخاب خودکار
8. **کلیک روی Connect** — ترافیک بازی شما اکنون از مسیر بهینه عبور می‌کند

**حالت TUN** (پیش‌فرض): با همه بازی‌ها کار می‌کند، نیاز به Administrator دارد.
**حالت Proxy**: بازی/برنامه‌تان را روی `127.0.0.1:1080` (SOCKS5) یا `127.0.0.1:8080` (HTTP) تنظیم کنید.

#### اندروید

1. **دانلود** APK از [Releases](https://github.com/IronWall-Systems/zping-releases/releases/latest)
2. **فعال‌سازی** «نصب از منابع ناشناس» برای مرورگر/مدیریت فایل
3. **نصب** APK
4. **باز کردن ZPing**، اجازه VPN را هنگام درخواست تأیید کنید
5. **ورود** و انتخاب بازی‌ها
6. **بزنید Connect** برای شروع شتاب‌دهی

---

## Русский

### Обзор

**ZPing** — это игровой ускоритель с низкой задержкой и VPN, созданный для снижения пинга, устранения потерь пакетов и стабилизации соединения в онлайн-играх. Используя глобальную сеть ретрансляторов (relay-серверов), ZPing направляет ваш игровой трафик через оптимизированные маршруты, давая вам конкурентное преимущество за счет более низкой задержки и плавного геймплея.

### Основные возможности

- **Режимы TUN и Proxy** — Полноценный системный виртуальный адаптер TUN для игр, не поддерживающих прокси, а также режим SOCKS5/HTTP Proxy для приложений, которые это поддерживают
- **Автоматический Failover на два сервера** — Автоматически переключается на резервный ретранслятор при сбое основного, обеспечивая игровые сессии без простоя
- **Динамическое переключение портов (Port Hopping)** — Ротация UDP-портов в реальном времени для обхода троттлинга на основе портов и ограничений файрвола
- **Поигровая маршрутизация** — Направляет через ускоритель только выбранные игры, остальной трафик идет по обычному соединению
- **Кроссплатформенность** — Поддержка Windows, Android и Linux
- **Zero-Logging** — Никаких логов трафика, никакого отслеживания активности пользователя, архитектура с приоритетом приватности

### Скачать

Получите последние установщики на [GitHub Releases](https://github.com/IronWall-Systems/zping-releases/releases/latest):

| Платформа | Файлы |
|-----------|-------|
| **Windows** | `ZPing_*_x64-setup.exe` (NSIS установщик)<br>`ZPing_*_x64_en-US.msi` (MSI установщик) |
| **Android** | `app-universal-release.apk` (Universal APK, требует подписи для Play Store) |

> **Примечание:** Замените `*` на номер версии (например, `0.1.11`). Всегда проверяйте SHA256 контрольные суммы из `SHA256SUMS.txt` в активах релиза.

### Установка и использование

#### Windows

1. **Скачайте** последний `.exe` или `.msi` с [Releases](https://github.com/IronWall-Systems/zping-releases/releases/latest)
2. **Запустите от имени администратора** (обязательно для установки TUN-адаптера)
3. **Следуйте инструкциям установщика** — он установит драйвер TUN и службу ZPing
4. **Запустите ZPing** из меню Пуск
5. **Войдите в аккаунт** или создайте новый
6. **Выберите игру** из списка или добавьте собственный исполняемый файл
7. **Выберите регион ретранслятора** (Германия, Франция, Турция) или разрешите Auto-Select выбрать лучший
8. **Нажмите Connect** — ваш игровой трафик теперь идет через оптимизированный путь

**Режим TUN** (по умолчанию): Работает со всеми играми, требует прав администратора.
**Режим Proxy**: Настройте игру/приложение на использование `127.0.0.1:1080` (SOCKS5) или `127.0.0.1:8080` (HTTP).

#### Android

1. **Скачайте** APK с [Releases](https://github.com/IronWall-Systems/zping-releases/releases/latest)
2. **Включите** «Установка из неизвестных источников» для браузера/файлового менеджера
3. **Установите** APK
4. **Откройте ZPing**, разрешите VPN при запросе
5. **Войдите** и выберите игры
6. **Нажмите Connect** для запуска ускорения

---

### Verifying Downloads

Every release includes a `SHA256SUMS.txt` file. Verify your download:

```bash
# Windows (PowerShell)
Get-FileHash ZPing_0.1.11_x64-setup.exe -Algorithm SHA256

# Linux/macOS
sha256sum -c SHA256SUMS.txt
```

### Links

- **Latest Release**: https://github.com/IronWall-Systems/zping-releases/releases/latest
- **All Releases**: https://github.com/IronWall-Systems/zping-releases/releases
- **Source Code**: https://github.com/IronWall-Systems/zping-app (private)
- **Issues**: https://github.com/IronWall-Systems/zping-releases/issues

---

*This repository contains **only compiled release binaries**. No source code, secrets, or server keys are stored here.*