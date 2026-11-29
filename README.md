# Basketball Scoring App (Flutter)

A courtside scoreboard for a single basketball game: two teams, game clock, shot clock, fouls, timeouts, player rosters and a full-time summary. Arabic RTL interface with a dark theme.

- Live score and game clock with start, pause, resume and per-period reset, plus undo for game actions
- 24-second shot clock that resets to 24 on a score change and stops when the game clock is paused or a timeout is taken
- Per-quarter team fouls with a Bonus indicator at 5, and timeouts that pause the clock
- 12-player rosters per team with 5 on court, player fouls and substitutions that keep each player's points and fouls
- Quarter-by-quarter score table, overtime when the score is tied after Q4, and an end-of-game summary with winner, margin and top scorers

Stack: Flutter 3 / Dart 3, Material 3, ChangeNotifier-based state (`GameController`) over a pure-Dart `GameEngine` use case, split into `domain` / `presentation` / `core` layers, with `wakelock_plus`, `google_fonts` (Cairo) and `flutter_localizations` for Arabic RTL. Unit and widget tests live in `test/`.

Run: `flutter pub get`, then `flutter run`. Tests: `flutter test`.

---

# سلة سكور | Basketball Scoreboard

تطبيق Flutter/Dart لإدارة وحساب نتائج مباريات كرة السلة، بواجهة عربية (RTL) وثيم داكن، مع دعم الموبايل والتابلت.

## لقطات الشاشة

<p align="center">
  <img src="screenshots/setup.png" alt="شاشة الإعداد" width="270"/>
  <img src="screenshots/quarters.png" alt="تفصيل الكورترات" width="270"/>
</p>
<p align="center">
  <img src="screenshots/game.png" alt="شاشة المباراة أثناء اللعب" width="85%"/>
</p>
<p align="center">
  <img src="screenshots/players.png" alt="قائمة اللاعبين على الملعب" width="85%"/>
</p>
<p align="center">
  <img src="screenshots/summary.png" alt="ملخص نهاية المباراة" width="85%"/>
</p>

## نظرة عامة

يوفر التطبيق لوحة نتائج احترافية لمباراة كرة سلة بين فريقين، مع مؤقت المباراة، ساعة الهجمة 24 ثانية، إدارة الفاولات والتايم أوت، قائمة لاعبين لكل فريق، وملخص نهاية المباراة.

## أبرز الميزات

### 1) إعداد المباراة
- إدخال أسماء الفريقين (مع قيم افتراضية عند ترك الحقل فارغًا).
- اختيار مدة الكورتر: 5 / 8 / 10 / 12 دقيقة.
- اختيار مدة الوقت الإضافي: 3 / 5 دقائق.
- اختيار عدد التايم أوت لكل فريق: 3 / 5.
- شاشة Splash مع انتقال إلى شاشة الإعداد.

### 2) لوحة النتيجة والمباراة
- عرض النتيجة لكل فريق مع تصميم واضح ومتجاوب.
- **تعديل النتيجة بالسحب/التمرير**: يمكن سحب النتيجة رأسيًا للأعلى/للأسفل (مع دعم عجلة الماوس) لتعديل النتيجة مباشرة.
- دعم RTL كامل واللغة العربية.
- منع قفل الشاشة أثناء المباراة باستخدام `wakelock_plus`.

### 3) مؤقت المباراة وساعة الهجمة
- ساعة المباراة تنازلية لكل كورتر (افتراضي 10:00).
- حالات التحكم: بدء / إيقاف مؤقت / استئناف / إعادة ضبط الفترة.
- **ساعة هجمة 24 ثانية**:
  - إعادة ضبط تلقائي إلى 24 عند تسجيل النقاط/تعديل النتيجة أو بدء فترة جديدة.
  - أزرار إعادة ضبط سريعة: **24** و **14**.
  - تتوقف تلقائيًا عند إيقاف ساعة المباراة، وعند التايم أوت، وعند تسجيل فاول لاعب.
  - تحذير بصري (نبض/لون خطر) عند بقاء 5 ثوانٍ أو أقل.

### 4) الكورترات والوقت الإضافي
- كورترات أساسية Q1–Q4.
- انتقال تلقائي للوقت الإضافي عند التعادل بعد نهاية الوقت الأصلي.
- تحديد الفائز في نهاية المباراة بعد حسم النتيجة.
- عرض تفصيل الأشواط في جدول النتيجة وملخص النهاية.

### 5) الفاولات والتايم أوت
- تتبع فاولات الفريق لكل كورتر مع مؤشر **Bonus** عند 5 فاولات.
- تايم أوت لكل فريق كنقاط قابلة للنقر، مع إيقاف المؤقت عند الاستخدام.
- إمكانية التراجع عن التايم أوت (تصحيح).

### 6) قائمة اللاعبين والتبديلات
- كل فريق يحتوي على **12 لاعبًا** افتراضيًا.
- **5 لاعبين نشطين** على الملعب + لاعبي الدكة.
- تسجيل فاول للاعب محدد على الملعب (يزيد فاول اللاعب وفاول الفريق في الفترة).
- **تبديل اللاعبين**: عند خروج لاعب ودخول بديل، يحتفظ البديل بعدد أخطائه ونقاطه المسجلة.
- عرض ملخص سريع لنقاط/أخطاء اللاعبين النشطين.

### 7) ملخص نهاية المباراة
- كارت/حوار ملخص غني عند انتهاء المباراة يشمل:
  - النتيجة النهائية وحالة الفائز/التعادل.
  - تفصيل الأشواط Quarter-by-quarter.
  - أبرز المسجلين.
  - أخطاء اللاعبين والتشكيلة النشطة لكل فريق.
  - أزرار: مباراة جديدة / إغلاق.

### 8) تحسينات تجربة الاستخدام
- زر **تراجع (Undo)** للإجراءات.
- تأكيد قبل إعادة ضبط الكورتر/المباراة أو الخروج أثناء مباراة نشطة.
- اهتزاز (Haptic feedback) عند الإجراءات المهمة.
- واجهة داكنة بألوان فرق مميزة (برتقالي/تركواز).
- دعم أحجام شاشات مختلفة (موبايل/تابلت، أفقي/رأسي حسب الجهاز).

## البنية المعمارية (Clean Architecture)

تم تنظيم المشروع بطبقات واضحة لفصل المسؤوليات:

```text
lib/
  core/
    constants/      # النصوص والثوابت
    theme/          # الألوان والثيم والأدوات المشتركة
  domain/
    entities/       # كيانات المجال: GameState, GameConfig, Player, TeamRoster...
    enums/          # مثل GameStatus
    usecases/       # منطق المباراة: GameEngine
  presentation/
    controllers/    # GameController (ChangeNotifier + Timer/Wakelock)
    screens/        # Splash / Setup / Game
    widgets/        # مكونات UI قابلة لإعادة الاستخدام
  main.dart
```

### مبدأ الفصل
- **Domain**: يحتوي على قواعد ومنطق اللعبة المستقل عن Flutter UI قدر الإمكان.
- **Presentation**: تعرض الحالة وتتعامل مع تفاعل المستخدم والمؤقتات/الخدمات الخاصة بالواجهة.
- **Core**: عناصر مشتركة مثل الثيم والنصوص.

## التقنيات والحزم

- Flutter 3 / Dart 3
- Material 3 (Dark Theme)
- `google_fonts` (خط Cairo)
- `wakelock_plus` (منع قفل الشاشة أثناء المباراة)
- `flutter_localizations` لدعم اللغة العربية و RTL

## التشغيل محليًا

### المتطلبات
- Flutter SDK مثبت (إصدار مستقر حديث)
- Android Studio / VS Code / Android SDK
- جهاز أو محاكي Android/iOS

### الأوامر

```bash
flutter pub get
flutter run
```

لبناء APK:

```bash
flutter build apk
```

## Software Testing (الاختبارات)

تم إضافة اختبارات للتأكد من صحة منطق اللعبة وسلوك التحكم.

### تشغيل الاختبارات

```bash
flutter test
```

### اختبارات التحليل الساكن

```bash
flutter analyze
```

### ملفات الاختبار الحالية

- `test/game_engine_test.dart`  
  اختبارات وحدة لمنطق المجال (GameEngine)، تشمل:
  - الانتقال إلى وقت إضافي عند التعادل بعد Q4، واستمرار OT عند التعادل.
  - إنهاء المباراة وحساب النتيجة والفائز والفارق.
  - وصول الفاولات إلى 5 (Bonus) وتصفير فاولات الكورتر الجديد.
  - منع نقصان النتيجة تحت الصفر.
  - سلوك التايم أوت مع إيقاف الساعة.
  - سلوك انتهاء الوقت ومنع التشغيل بعد `timeUp`.
  - `resetPeriod` و `resetGame`.
  - التراجع `undo`.

- `test/game_controller_test.dart`  
  اختبارات لوحدة التحكم في العرض:
  - التراجع عبر `GameController`.
  - إيقاف الساعة عند استخدام التايم أوت أثناء التشغيل.

- `test/widget_test.dart`  
  اختبار Smoke للتأكد من بناء التطبيق.

## ملاحظات بناء Android

إذا واجهت مشكلة Gradle/Kotlin cache مثل:
`Could not close incremental caches ...` أو مشاكل `package_info_plus`، جرّب:

```bash
flutter clean
flutter pub get
flutter run
```

وإذا استمرت المشكلة:

```bash
cd android
gradlew.bat --stop
cd ..
flutter clean
flutter pub get
flutter run
```

## ما تم تنفيذه/تحسينه (ملخص العمل)

- بناء التطبيق الأساسي للوحة نتائج كرة السلة (فرق، نقاط، فاولات، تايم أوت، كورترات، نتيجة).
- واجهة عربية RTL وثيم داكن وخط Cairo.
- إعادة هيكلة المشروع إلى **Clean Architecture**.
- إصلاح مشاكل overflow في كارت الفريق وجعل الواجهة أكثر استجابة.
- إضافة/تحسين ميزات UI: نتيجة كبيرة متحركة، أزرار/تفاعل أفضل، تراجع، Bonus، تايم أوت، إلخ.
- إضافة **ساعة هجمة 24 ثانية** مع إعادة ضبط 24/14 وإيقاف تلقائي وتحذير بصري.
- إضافة **التحكم بالنتيجة بالسحب/التمرير**.
- إضافة **قائمة 12 لاعب، 5 نشطين، أخطاء فردية، وتبديلات** مع الحفاظ على أخطاء اللاعب.
- تعبئة **كارت ملخص نهاية المباراة** بالتفاصيل المطلوبة.
- إضافة **اختبارات برمجية** وتحسين قابلية الاختبار.

## لقطات الشاشة / فيديو (اختياري)

يمكنك إضافة صور من مجلد `screenshots/` أو روابط فيديو هنا:
- `screenshots/splash.png`
- `screenshots/setup.png`
- `screenshots/game.png`
- `screenshots/summary.png`

## الترخيص

أضف ملف ترخيص إذا رغبت بنشر المشروع بشكل مفتوح (مثل MIT).
