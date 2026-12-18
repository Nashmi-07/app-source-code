اوك يلا نبلش شغل
يلا نبلش من الصفر، ونبني التطبيق خطوة بخطوة، بحيث تفهم كل جزء فيه مش بس تنسخ الكود.

مبدئياً رح نعتمد هاي التقنيات، إذا هدفك تتعلم الـ Full Stack:

الجزء

التقنية

Frontend

Flutter

Programming Language

Dart

Backend

Python

API

FastAPI

Database

PostgreSQL

Hosting

Render + Neon

Version Control

Git + GitHub

خطة العمل
Project Roadmap

0 / 10

تجهيز بيئة التطوير (Development Environment)

إنشاء مشروع Flutter

تصميم قاعدة البيانات

بناء الـ Backend والـ API

ربط الـ API مع قاعدة البيانات

بناء واجهات التطبيق

ربط Flutter مع الـ API

إضافة تسجيل الدخول والصلاحيات

اختبار التطبيق

نشر التطبيق على الإنترنت
الخطوة الأولى: تجهيز جهازك
بما إنك بتستخدم Mac، افتح الـ Terminal ونفّذ الأوامر التالية، كل أمر لحاله:

flutter --version

python3 --version

git --version

brew --version

هيك بنعرف شو مثبت عندك وشو ناقص، وما بنضيع وقت بإعادة تثبيت البرامج.

بس قبل ما نبلش بالبرمجة، بدي أعرف شغلة: بدنا نبني تطبيق عيادة العلاج الطبيعي اللي اشتغلنا على تحليل متطلباته سابقاً، ولا عندك فكرة تطبيق جديدة؟

ابعثلي نتائج الأوامر واحكيلي شو التطبيق اللي بدنا نبنيه، ومنبلش عملياً.
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


جيت وبايثون عندي
ممتاز، هيك عندك Git وPython جاهزين.

ضل نجهز Flutter وDart.

1. تثبيت Flutter
افتح الـ Terminal وتأكد إذا عندك Homebrew:

brew --version

إذا موجود، نفّذ:

brew install --cask flutter

ملاحظة: لما تثبت Flutter، لغة Dart بتنزل معه تلقائياً، ما تحتاج تثبتها بشكل منفصل.

2. التأكد من التثبيت
بعد ما يخلص التثبيت، نفّذ:

flutter --version

وبعدين:

flutter doctor

الأمر الأخير بفحص جهازك وبحدد شو الأدوات الناقصة لتطوير التطبيقات.

3. الأدوات المطلوبة
Development Environment

2/9

Git

Python

Flutter SDK

Dart SDK

VS Code

Flutter & Dart Extensions

Xcode (iOS & macOS)

Android Studio (Android)

PostgreSQL
مش ضروري تثبت كل شيء هسا، بنثبت كل أداة حسب حاجتنا إلها.

ابعثلي نتيجة flutter doctor بعد التثبيت، ومنكمل عليها مباشرة.

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

طيب بدكاش نشرح كيف بدي تكون واجهة المستخدم ؟
وااذا في اي اضافات او اشياء زي هيك
آه أكيد، وهيك أصلاً الشغل الصح. قبل ما نبلش نكتب الكود، لازم نحدد فكرة التطبيق، وتصميمه، ووظائفه، حتى ما نضطر نعيد بناء أجزاء منه بالمستقبل.

خلينا نرتب المشروع على المراحل التالية:

المرحلة

شو بنعمل فيها؟

Requirements

تحديد متطلبات التطبيق

UI/UX Design

تصميم الواجهات وتجربة المستخدم

System Architecture

تحديد هيكل النظام والتقنيات

Database Design

تصميم قاعدة البيانات والعلاقات

Backend & API

برمجة العمليات والمنطق والصلاحيات

Frontend

برمجة الواجهات باستخدام Flutter

Integration

ربط جميع أجزاء النظام

Testing

اختبار التطبيق

Deployment

نشر التطبيق

هسا بدي منك تحكيلي عن هاي الأمور:
فكرة التطبيق: شو الهدف منه وشو المشكلة اللي بحلها؟

المستخدمين: مين رح يستخدمه، وهل في أنواع مستخدمين وصلاحيات مختلفة؟

الواجهات: شو الصفحات اللي بدك إياها وكيف بتتخيل شكلها؟

التصميم: الألوان، الخطوط، الحركات (Animations)، وDark Mode.

الوظائف: شو العمليات اللي بدك المستخدم يقدر يعملها؟

الإضافات: إشعارات، دردشة، ذكاء اصطناعي، خرائط، رفع ملفات، وغيرها.

المنصات: موبايل، دسكتوب، ويب، أو جميعها؟

اللغات: عربي، إنجليزي، أو الاثنين مع إمكانية التبديل؟

ومش ضروري تكون محدد كل هاي الأمور من هسا. بنقدر نناقشها مع بعض، وأنا أقترح عليك إضافات وتحسينات وأوضحلك صعوبة تنفيذها وتكاليفها، وإذا بتحتاج خدمات خارجية أو لا.

كمان بقدر نعمل تصميم مبدئي للواجهات Wireframe وPrototype قبل البرمجة، عشان تشوف كيف رح يكون شكل التطبيق.

خلينا نبدأ بفكرة التطبيق نفسها. احكيلي عنها بالتفصيل وبطريقتك، حتى لو أفكارك مش مرتبة، وأنا برتبها معك وبنناقشها وحدة وحدة.


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


flutter downloaded
تمام، هيك صار عنا:

✓ Python

✓ Git

✓ Homebrew

✓ Flutter

✓ Dart (بنزل مع Flutter)

1. نفحص بيئة التطوير
افتح الـ Terminal واكتب:

flutter doctor -v

هذا الأمر رح يبين شو الأدوات الجاهزة وشو الناقص عندك.

2. محرر الأكواد (IDE)
إذا عندك VS Code، افتحه وثبت الإضافات التالية من قسم Extensions:

Flutter

Dart

إذا مش موجود عندك، بتقدر تثبته باستخدام:

brew install --cask visual-studio-code

3. خطة بناء تطبيقنا
قبل ما نبدأ بالبرمجة، زي ما اتفقنا، بدنا نحدد:

Development Environment — قيد التجهيز

Application Requirements

UI/UX Design

System Architecture

Database Design

Backend & API

Flutter Development

Testing & Deployment

ابعثلي نتيجة flutter doctor -v، وبنفس الوقت احكيلي عن فكرة التطبيق اللي بدك نبنيه، وكيف بتتخيل واجهة المستخدم والإضافات اللي بدك إياها.

بدي نبنيه بطريقة احترافية من البداية، مش مجرد تطبيق تجريبي.

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

[!] Android toolchain - develop for Android devices (Android SDK version 36.0.0) [3.8s]

    • Android SDK at /Users/nashmi/Library/Android/sdk

    • Emulator version 37.2.12.0 (build_id 16428233) (CL:N/A)

    ✗ cmdline-tools component is missing.

      Try installing or updating Android Studio.

      Alternatively, download the tools from https://developer.android.com/studio#command-line-tools-only and make sure to set the ANDROID_HOME environment variable.

      See https://developer.android.com/studio/command-line for more details.

    ✗ Android license status unknown.

      Run `flutter doctor --android-licenses` to accept the SDK licenses.

      See  for more details.

[!] Xcode - develop for iOS and macOS [90ms]

    ✗ Xcode installation is incomplete; a full installation is necessary for iOS and macOS development.

      Download at: 

      Or install Xcode via the App Store.

      Once installed, run:

        sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer

        sudo xcodebuild -runFirstLaunch

    ! CocoaPods not installed.

        CocoaPods is a package manager for iOS or macOS platform code.

        Without CocoaPods, plugins will not work on iOS or macOS.

        For more info, see 

      For installation instructions, see 
















هيك Flutter نفسه شغال، لكن في بعض الأدوات الناقصة لتطوير تطبيقات Android وiOS وmacOS.
وضع جهازك حالياً
الأداة	الحالة
Flutter	✓ جاهز
Dart	✓ جاهز
Android SDK	✓ جاهز
Android Emulator	✓ مثبت
Android Command-line Tools	✗ ناقص
Android Licenses	! غير مؤكدة
Xcode	! التثبيت غير مكتمل
CocoaPods	✗ غير مثبت

بدنا نحلهم بالترتيب، ومش محتاج تعيد تثبيت Flutter.
1. حل مشكلة Android
ما تحتاج تعيد تنزيل Android Studio إذا كان موجود عندك.

افتح Android Studio وروح على:

Settings → Languages & Frameworks → Android SDK → SDK Tools

فعّل الخيارات التالية:
- Android SDK Command-line Tools (latest)
- Android SDK Platform-Tools
- Android SDK Build-Tools
اضغط Apply ثم OK.

بعد اكتمال التثبيت، افتح الـ Terminal ونفّذ:
flutter doctor --android-licenses


اقرأ اتفاقيات الاستخدام واضغط y للموافقة عليها. 
docs.flutter.dev+1

2. حل مشكلة Xcode
الـ Xcode هو اللي بسمحلك تبني وتشغّل تطبيقات iPhone وmacOS.

نزّل النسخة الكاملة من Xcode – App Store، أو افتحه إذا كان مثبت عندك وتأكد من اكتمال تثبيته.

بعدها نفّذ الأوامر التالية بالترتيب:
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer


sudo xcodebuild -runFirstLaunch


sudo xcodebuild -license


ولتنزيل محاكي iPhone:
xcodebuild -downloadPlatform iOS



docs.flutter.dev+1
3. تثبيت CocoaPods
بما إنه صار عندك Homebrew، الموضوع بسيط:
brew install cocoapods


وتأكد من تثبيته:
pod --version


CocoaPods بساعد Flutter على استخدام بعض المكتبات والإضافات الخاصة بأنظمة Apple.
4. إعادة الفحص
flutter doctor -v


إذا حليت كل المشاكل، المفروض تشوف علامات خضراء بجانب الأدوات.

ملاحظة مهمة: مش ضروري نستنى تجهيز Android وXcode حتى نبلش نبني التطبيق. بنقدر نبلش بتصميم الواجهات وبرمجتها وتجربتها على Chrome إذا كان جاهز عندك، وبعدين نشغّل نفس المشروع على الموبايل والدسكتوب.












  






انا هاذ كله بس اخلص حظطر امسحه بتعرف صح














آه طبعاً، بتقدر تمسح كل أدوات التطوير بعد ما تخلص بناء التطبيق، والتطبيق نفسه رح يضل يشتغل بشكل طبيعي.

لأنه في فرق بين Development Environment وFinal Application.
الأداة	بتحتاجها بعد الانتهاء؟
Flutter SDK	لا
Dart SDK	لا
Android Studio	لا
Android SDK	لا
Xcode	لا
CocoaPods	لا
Homebrew	لا
Python	فقط إذا الـ Backend شغال محلياً
API Hosting	نعم، إذا التطبيق يعتمد عليه
Database Hosting	نعم، إذا التطبيق يعتمد عليها

لما تخلص البرمجة، بتعمل Build للتطبيق، وبتحصل على نسخة مستقلة قابلة للتثبيت والتشغيل، حسب النظام المستهدف.

بس انتبه: احتفظ بالكود الأصلي على GitHub أو بمكان آمن، عشان إذا بدك تعدل التطبيق أو تضيف ميزة بالمستقبل، ما تضطر تبنيه من الصفر.

وإذا السبب إنك خايف على مساحة جهازك، فمش ضروري ننزل كل أدوات التطوير هسا. بنقدر نشتغل على Flutter باستخدام Chrome، وننزّل Xcode وأدوات Android لما نوصل لمرحلة اختبار التطبيق على الموبايل.

هيك بنوفر مساحة ووقت، خصوصاً إنه Xcode ومحاكيات الموبايل ممكن يستهلكوا عشرات الجيجابايت.

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
تمام هسا شو اعمل ؟
هسا بدنا نجهز Android بشكل كامل، وبعدها نعمل أول مشروع Flutter ونتأكد إنه بشتغل.

1. افتح Android Studio
إذا أنت على الشاشة الرئيسية، اختار:

More Actions → SDK Manager → SDK Tools

أما إذا فاتح مشروع، روح على:

Settings → Languages & Frameworks → Android SDK → SDK Tools

فعّل الخيارات التالية، إذا مش مفعّلة أصلاً:

Android SDK Command-line Tools (latest)

Android SDK Platform-Tools

Android SDK Build-Tools

اضغط Apply ثم OK.

2. وافق على تراخيص Android
افتح الـ Terminal واكتب:

flutter doctor --android-licenses

اقرأ التراخيص واضغط y للموافقة عليها.

3. تأكد إن كل شيء جاهز
flutter doctor

المهم يظهر عندك:

Flutter

Android toolchain

Android Studio

Xcode — تجاهله

4. أنشئ أول مشروع Flutter
إذا الخطوات السابقة نجحت، نفّذ:

cd ~/Desktop
flutter create my_app
cd my_app

هيك بصير عندك مشروع Flutter على سطح المكتب.

5. تأكد من الأجهزة المتاحة للتشغيل
flutter devices

اعمل لحد هون وابعثلي النتيجة. بعدها بنشغّل التطبيق التجريبي، وبنبدأ نناقش فكرة تطبيقك وتصميم واجهة المستخدم والوظائف والإضافات اللي بدك إياها قبل ما نكتب الكود الفعلي.


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
يلا نبلش كتابة الكود
يلا، هسا رح نكتب أول كود إلنا باستخدام Flutter وDart بدل التطبيق الافتراضي.

بما إنك لسه ما حددت فكرة التطبيق، رح نبدأ بواجهة رئيسية بسيطة ونطورها حسب التصميم اللي بدك إياه.

1. افتح ملف lib/main.dart
امسح الكود الموجود فيه بالكامل باستخدام Cmd + A، وحط الكود التالي:


import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My App'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome!',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                debugPrint('Button clicked');
              },
              child: const Text('Get Started'),
            ),
          ],
        ),
      ),
    );
  }
}

2. شغّل الكود
احفظ الملف باستخدام Cmd + S، ومن الـ Terminal داخل VS Code اكتب:

flutter run -d chrome

3. النتيجة المتوقعة
My App

Welcome!

Get Started

معاينة تقريبية للواجهة
4. افهم الكود اللي كتبناه
الكود

وظيفته

main()

نقطة بداية البرنامج

runApp()

تشغيل التطبيق

MaterialApp

إعدادات التطبيق العامة

Scaffold

الهيكل الأساسي للصفحة

AppBar

الشريط العلوي

Column

ترتيب العناصر عمودياً

Text

عرض النصوص

ElevatedButton

إنشاء زر

onPressed

تحديد شو بصير لما تكبس الزر

ThemeData

التحكم بالمظهر والألوان

كل عنصر من هاي العناصر بنسميه Widget، وتقريباً كل واجهات Flutter مبنية من Widgets.

5. ميزة مهمة جداً — Hot Reload
وأنت مشغل التطبيق، بتقدر تعدل الكود وتحفظه، وبعدين تضغط r داخل الـ Terminal لتشوف التعديلات مباشرة بدون إعادة تشغيل التطبيق بالكامل.

طيب اول شي بدي التطبيق اسمه 
physiotherapy facilates
اسم الشركة الصانعة اله harakeh software 
طبعا الواجهة بسيطة فيها التواصل مع الدعم
وفيها تسجيل الدخول 
او isgn up (زائر لاول مرة)
وبدي تبديل عربي وانجليزي
تمام، هسا صار عنا تصور لأول واجهة بالتطبيق.

Application Name: Physiotherapy Facilities

Developed by: Harakeh Software

Languages: Arabic & English

Design: بسيط، طبي، ومرتب.

Login: للمستخدم المسجل سابقاً.

Sign Up: للمستخدم الجديد.

Contact Support: للتواصل مع الدعم الفني.

صححت كتابة Facilates إلى Facilities، ومعناها مرافق أو منشآت.

1. التصميم المبدئي للواجهة
جرب تبديل اللغة من المعاينة التالية:

9:41


العربية

Physiotherapy Facilities
Welcome to your physiotherapy platform


Log In


Sign Up


Contact Support

Developed by

Harakeh Software

معاينة تفاعلية للتصميم المقترح
اخترت اللون الأخضر الطبي بشكل مبدئي، وبنقدر نغيره لاحقاً.

2. إضافة دعم اللغة العربية
افتح الـ Terminal داخل VS Code ونفّذ:

flutter pub add flutter_localizations --sdk=flutter

هاي المكتبة بتساعدنا ندعم اللغة العربية واتجاه الكتابة من اليمين لليسار RTL تلقائياً.

3. كتابة الكود
افتح ملف lib/main.dart، وامسح الكود القديم وحط الكود التالي:


import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const PhysiotherapyApp());
}

class PhysiotherapyApp extends StatefulWidget {
  const PhysiotherapyApp({super.key});

  @override
  State<PhysiotherapyApp> createState() =>
      _PhysiotherapyAppState();
}

class _PhysiotherapyAppState
    extends State<PhysiotherapyApp> {

  bool isArabic = false;

  void changeLanguage() {
    setState(() {
      isArabic = !isArabic;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Physiotherapy Facilities',
      debugShowCheckedModeBanner: false,

      // Language settings
      locale: Locale(isArabic ? 'ar' : 'en'),

      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],

      localizationsDelegates:
          GlobalMaterialLocalizations.delegates,

      // Application design
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF087E76),
        scaffoldBackgroundColor: const Color(0xFFF5FAF9),
      ),

      home: WelcomePage(
        isArabic: isArabic,
        changeLanguage: changeLanguage,
      ),
    );
  }
}

class WelcomePage extends StatelessWidget {
  final bool isArabic;
  final VoidCallback changeLanguage;

  const WelcomePage({
    super.key,
    required this.isArabic,
    required this.changeLanguage,
  });

  String tr(String english, String arabic) {
    return isArabic ? arabic : english;
  }

  void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: changeLanguage,
            icon: const Icon(Icons.language),
            label: Text(isArabic ? 'English' : 'العربية'),
          ),
          const SizedBox(width: 12),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 400,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // Application logo
                  const Icon(
                    Icons.monitor_heart_outlined,
                    size: 100,
                    color: Color(0xFF087E76),
                  ),

                  const SizedBox(height: 24),

                  // Application name
                  const Text(
                    'Physiotherapy Facilities',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    tr(
                      'Welcome to your physiotherapy platform',
                      'أهلاً بك في نظام العلاج الطبيعي',
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // Login button
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 55),
                    ),
                    onPressed: () {
                      showMessage(
                        context,
                        tr(
                          'Login will be available soon',
                          'سيتم إضافة تسجيل الدخول لاحقاً',
                        ),
                      );
                    },
                    child: Text(
                      tr('Log In', 'تسجيل الدخول'),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Sign Up button
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 55),
                    ),
                    onPressed: () {
                      showMessage(
                        context,
                        tr(
                          'Sign up will be available soon',
                          'سيتم إضافة إنشاء الحساب لاحقاً',
                        ),
                      );
                    },
                    child: Text(
                      tr('Sign Up', 'إنشاء حساب'),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Support button
                  TextButton.icon(
                    onPressed: () {
                      showMessage(
                        context,
                        tr(
                          'Support details will be added later',
                          'سيتم إضافة معلومات الدعم لاحقاً',
                        ),
                      );
                    },
                    icon: const Icon(Icons.headset_mic_outlined),
                    label: Text(
                      tr('Contact Support', 'تواصل مع الدعم'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      // Developer information
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr('Developed by', 'تم التطوير بواسطة'),
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 4),
              const Text(
                'Harakeh Software',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

4. شغّل التطبيق
احفظ الملف باستخدام Cmd + S، ثم نفّذ:

flutter run -d chrome

5. شو أنجزنا وشو ضل علينا؟
Application Name
Company Name
Welcome Page
Arabic & English
RTL & LTR
Responsive Design
Login Page
Sign Up Page
Contact Support Page
Save Language Preference
User Roles & Permissions
Backend & API
Database
حالياً تبديل اللغة شغّال فعلياً بالكود، أما أزرار التسجيل والدعم فبتعرض رسائل مؤقتة، ولسه ما ربطناها بصفحات أو قاعدة بيانات.

6. إضافات بقترحها عليك
الإضافة

وظيفتها

Splash Screen

ظهور شعار الشركة عند تشغيل التطبيق

Remember Me

إبقاء المستخدم مسجل الدخول

Forgot Password

استعادة كلمة المرور

Dark Mode

الوضع الليلي

Save Language

حفظ اللغة حتى بعد إغلاق التطبيق

Biometric Login

تسجيل الدخول بالبصمة

Privacy Policy

سياسة خصوصية بيانات المرضى

بس في نقطة مهمة قبل ما نبني الـ Login والـ Sign Up: هل بدك التطبيق يخدم عدة عيادات علاج طبيعي مختلفة، بحيث كل عيادة إلها موظفين ومرضى وبيانات مستقلة، ولا التطبيق مخصص لعيادة واحدة فقط؟

لأنه هذا القرار رح يأثر بشكل كبير على تصميم قاعدة البيانات والصلاحيات والـ API.


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
حلو عشان نتفق معلومات الدخول الرقم الوطني وكلمة سر ورقم تلفون
وكل رقم وطني مسموحله حساب واحد فقط هاي اتوقع بالداتابيس بنعملها
طيب هسا بدنا صفحات التسجيل
حلو، هيك بنعتمد على الرقم الوطني (National ID) كمعرّف أساسي لحساب المستخدم، وكل رقم وطني مسموحله حساب واحد فقط.

1. نتفق على معلومات التسجيل
المعلومات

Log In

Sign Up

National ID — الرقم الوطني

✓

✓

Phone Number — رقم الهاتف

✓

✓

Password — كلمة المرور

✓

✓

Confirm Password — تأكيد كلمة المرور

—

✓

Forgot Password — نسيت كلمة المرور

✓

—

مبدئياً خليت تسجيل الدخول يتطلب المعلومات الثلاث زي ما طلبت، وأضفت تأكيد كلمة المرور عند إنشاء الحساب.

وبالنسبة لمنع تكرار الرقم الوطني، كلامك صحيح، بنعملها بالـ Database باستخدام UNIQUE مع NOT NULL، وبنتحقق منها بالـ Backend أيضاً.

2. شكل صفحات التسجيل

العربية

Log In
Sign Up
Welcome Back
Enter your account details
National ID
0000000000
Phone Number
07XXXXXXXX
Password
Enter password

Forgot password?


Log In

Physiotherapy Facilities

Harakeh Software

معاينة تفاعلية — استخدم بيانات وهمية للتجربة.
3. تنظيم ملفات المشروع
بدنا نبلش نفصل الصفحات عن بعضها، بدل ما يكون كل الكود داخل main.dart.

داخل VS Code، اعمل مجلد اسمه screens داخل lib، وداخله ملف جديد اسمه auth_page.dart.

my_app

lib

main.dart

screens

auth_page.dart
New

android

pubspec.yaml

رح نخلي صفحتي تسجيل الدخول وإنشاء الحساب بملف واحد حالياً، لأنهم بتشاركوا بمعظم العناصر.

4. كود auth_page.dart
انسخ الكود التالي بالكامل داخل الملف الجديد:


import 'package:flutter/material.dart';

class AuthPage extends StatefulWidget {
  final bool isSignUp;
  final VoidCallback onChangeLanguage;

  const AuthPage({
    super.key,
    required this.isSignUp,
    required this.onChangeLanguage,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {

  final formKey = GlobalKey<FormState>();

  final nationalIdController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  late bool isSignUp;
  bool hidePassword = true;

  @override
  void initState() {
    super.initState();
    isSignUp = widget.isSignUp;
  }

  @override
  void dispose() {
    nationalIdController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Convert Arabic numbers to English numbers
  String normalizeDigits(String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';

    for (int i = 0; i < 10; i++) {
      value = value.replaceAll(arabic[i], '$i');
      value = value.replaceAll(persian[i], '$i');
    }

    return value.trim();
  }

  @override
  Widget build(BuildContext context) {

    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    String tr(String en, String ar) {
      return isArabic ? ar : en;
    }

    void showMessage(String message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: widget.onChangeLanguage,
            icon: const Icon(Icons.language),
            label: Text(isArabic ? 'English' : 'العربية'),
          ),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),

              child: Form(
                key: formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // Page icon
                    Icon(
                      isSignUp
                          ? Icons.person_add_alt_1_outlined
                          : Icons.person_outline,
                      size: 85,
                      color: const Color(0xFF087E76),
                    ),

                    const SizedBox(height: 20),

                    // Page title
                    Text(
                      isSignUp
                          ? tr('Create Account', 'إنشاء حساب')
                          : tr('Welcome Back', 'أهلاً بعودتك'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      tr(
                        'Enter your account details',
                        'أدخل معلومات حسابك',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 35),

                    // National ID
                    TextFormField(
                      controller: nationalIdController,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,

                      decoration: InputDecoration(
                        labelText: tr('National ID', 'الرقم الوطني'),
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: const OutlineInputBorder(),
                      ),

                      validator: (value) {
                        final id = normalizeDigits(value ?? '');

                        if (!RegExp(r'^[0-9]{10}$').hasMatch(id)) {
                          return tr(
                            'Enter a valid 10-digit National ID',
                            'أدخل رقماً وطنياً من 10 أرقام',
                          );
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // Phone number
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,

                      decoration: InputDecoration(
                        labelText: tr('Phone Number', 'رقم الهاتف'),
                        prefixIcon: const Icon(Icons.phone_outlined),
                        border: const OutlineInputBorder(),
                      ),

                      validator: (value) {
                        final phone = normalizeDigits(value ?? '');

                        if (!RegExp(
                          r'^(07[0-9]{8}|\+9627[0-9]{8})$',
                        ).hasMatch(phone)) {
                          return tr(
                            'Enter a valid Jordanian phone number',
                            'أدخل رقم هاتف أردنياً صحيحاً',
                          );
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // Password
                    TextFormField(
                      controller: passwordController,
                      obscureText: hidePassword,
                      autocorrect: false,
                      enableSuggestions: false,

                      decoration: InputDecoration(
                        labelText: tr('Password', 'كلمة المرور'),
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),

                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),

                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return tr(
                            'Enter your password',
                            'أدخل كلمة المرور',
                          );
                        }

                        if (isSignUp && value.length < 8) {
                          return tr(
                            'Password must contain at least 8 characters',
                            'كلمة المرور يجب أن تتكون من 8 خانات على الأقل',
                          );
                        }

                        return null;
                      },
                    ),

                    // Confirm password (Sign Up only)
                    if (isSignUp) ...[
                      const SizedBox(height: 18),

                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: hidePassword,
                        autocorrect: false,
                        enableSuggestions: false,

                        decoration: InputDecoration(
                          labelText: tr(
                            'Confirm Password',
                            'تأكيد كلمة المرور',
                          ),
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                        ),

                        validator: (value) {
                          if (value != passwordController.text) {
                            return tr(
                              'Passwords do not match',
                              'كلمتا المرور غير متطابقتين',
                            );
                          }
                          return null;
                        },
                      ),
                    ],

                    // Forgot password (Log In only)
                    if (!isSignUp)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: () {
                            showMessage(
                              tr(
                                'Password recovery is not connected yet',
                                'استعادة كلمة المرور غير متاحة حالياً',
                              ),
                            );
                          },

                          child: Text(
                            tr('Forgot Password?', 'نسيت كلمة المرور؟'),
                          ),
                        ),
                      ),

                    const SizedBox(height: 25),

                    // Submit button
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 55),
                      ),

                      onPressed: () {
                        if (formKey.currentState!.validate()) {

                          // API connection will be added here

                          showMessage(
                            tr(
                              'Information validated. Server not connected yet.',
                              'تم التحقق من الحقول، الخادم غير متصل حالياً.',
                            ),
                          );
                        }
                      },

                      child: Text(
                        isSignUp
                            ? tr('Create Account', 'إنشاء حساب')
                            : tr('Log In', 'تسجيل الدخول'),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Switch between Log In and Sign Up
                    TextButton(
                      onPressed: () {
                        setState(() {
                          isSignUp = !isSignUp;
                          passwordController.clear();
                          confirmPasswordController.clear();
                          hidePassword = true;
                        });
                      },

                      child: Text(
                        isSignUp
                            ? tr(
                                'Already have an account? Log In',
                                'لديك حساب بالفعل؟ سجل الدخول',
                              )
                            : tr(
                                "Don't have an account? Sign Up",
                                'ليس لديك حساب؟ أنشئ حساباً',
                              ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'Harakeh Software',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

5. ربط الصفحات مع main.dart
مش مطلوب تمسح الكود القديم. بس بدنا نعدل عليه ثلاثة أشياء.

أولاً: أضف هذا الـ Import بأعلى الملف:

import 'screens/auth_page.dart';

ثانياً: روح على زر Log In واستبدل محتوى onPressed القديم بالتالي:

onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => AuthPage(
        isSignUp: false,
        onChangeLanguage: changeLanguage,
      ),
    ),
  );
},

ثالثاً: روح على زر Sign Up واستبدل محتوى onPressed بالتالي:

onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => AuthPage(
        isSignUp: true,
        onChangeLanguage: changeLanguage,
      ),
    ),
  );
},

الـ Navigator هو المسؤول عن التنقل بين صفحات التطبيق.

هسا احفظ الملفات وشغّل التطبيق:

flutter run -d chrome

6. شو أضفنا للتطبيق؟
Login Page
Sign Up Page
Arabic & English
Navigation Between Pages
Show / Hide Password
National ID Validation
Phone Number Validation
Password Validation
Confirm Password
Arabic & English Digits
National ID Uniqueness
Phone Verification (OTP)
Password Recovery
Password Hashing
Backend Authentication
Database Connection
مبدئياً افترضت إن التطبيق مخصص للأردن، وإن الرقم الوطني يتكون من 10 أرقام، وكلمة المرور من 8 خانات على الأقل. التحقق الحالي من صيغة البيانات فقط، وليس من صحة هوية الشخص أو ملكيته لرقم الهاتف.

7. كيف رح نعمل جدول الحسابات لاحقاً؟
Attribute

Data Type

Constraint

user_id

BIGINT

Primary Key

national_id

VARCHAR(10)

UNIQUE, NOT NULL

phone_number

VARCHAR(15)

NOT NULL

password_hash

TEXT

NOT NULL

created_at

TIMESTAMP

NOT NULL

is_active

BOOLEAN

NOT NULL

مهم جداً: بما إنه تطبيق طبي وفيه معلومات حساسة، ما رح نخزن كلمة المرور الأصلية بالـ Database، وإنما رح نستخدم Password Hashing مثل Argon2id، ونطبق التحقق والصلاحيات بالـ Backend.

وفي شغلة بدنا نتفق عليها قبل المرحلة الجايّة: هل إنشاء الحساب متاح فقط للمرضى، بينما حسابات الأطباء وموظفي الاستقبال والمدراء بتم إنشاؤها من الإدارة؟

أنا بفضل هيك، حتى ما يقدر أي شخص يسجل حاله كطبيب ويحصل على صلاحيات الوصول لملفات المرضى.


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
استنى بدي ياك تشيل الرقم من التسجيل
وتضيف انه لازم نحط الرقم ك معلومات الحساب فقط
تمام، بنشيل رقم الهاتف (Phone Number) من تسجيل الدخول وإنشاء الحساب، وبنخليه من معلومات الحساب الشخصية الإلزامية بعد إنشاء الحساب.

1. النظام الجديد
المعلومات

Log In

Sign Up

Account Information

National ID

✓

✓

✓

Password

✓

✓

—

Confirm Password

—

✓

—

Phone Number

—

—

✓

يعني المستخدم بنشئ حسابه بالرقم الوطني وكلمة المرور، وبعدها بننقله لصفحة Complete Your Profile لاستكمال معلومات حسابه، ومنها رقم الهاتف.

2. تعديل auth_page.dart
مش محتاج تعيد كتابة الكود كاملاً، فقط احذف الثلاث شغلات التالية:

أولاً: احذف تعريف الـ Controller:

final phoneController = TextEditingController();

ثانياً: احذف هذا السطر من دالة dispose():

phoneController.dispose();

ثالثاً: احذف قسم // Phone number بالكامل:

// Phone number
TextFormField(
  controller: phoneController,
  keyboardType: TextInputType.phone,
  textDirection: TextDirection.ltr,

  decoration: InputDecoration(
    labelText: tr('Phone Number', 'رقم الهاتف'),
    prefixIcon: const Icon(Icons.phone_outlined),
    border: const OutlineInputBorder(),
  ),

  validator: (value) {
    final phone = normalizeDigits(value ?? '');

    if (!RegExp(
      r'^(07[0-9]{8}|\+9627[0-9]{8})$',
    ).hasMatch(phone)) {
      return tr(
        'Enter a valid Jordanian phone number',
        'أدخل رقم هاتف أردنياً صحيحاً',
      );
    }

    return null;
  },
),

const SizedBox(height: 18),

3. آلية التسجيل الجديدة
Sign Up

National ID + Password
Create Account

التحقق من عدم تكرار الرقم الوطني
Complete Your Profile

إضافة رقم الهاتف ومعلومات الحساب
Home Page

الدخول إلى التطبيق

وبالـ Backend لاحقاً رح نخلي استكمال المعلومات إلزامياً قبل السماح للمستخدم باستخدام وظائف التطبيق.

حالياً عدّل صفحة التسجيل فقط، ولسه بدنا نبني صفحة Account Information ونربطها بالـ API والـ Database.

وكمان الرقم الوطني رح يضل UNIQUE، بحيث كل شخص مسموحله حساب واحد فقط.


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
give me the entire code to copy and tell me where to put
أكيد، رح أعطيك الكود كاملاً حتى ما تضطر تحذف أو تعدل أسطر بنفسك.

رح نعتمد الآلية التالية:

Log In: الرقم الوطني وكلمة المرور فقط.

Sign Up: الرقم الوطني وكلمة المرور وتأكيدها.

Account Information: رقم الهاتف إلزامي بعد إنشاء الحساب.

دعم اللغة العربية والإنجليزية في جميع الصفحات.

منع تكرار الرقم الوطني لاحقاً عند ربط الـ Database.

1. ترتيب الملفات داخل VS Code
اعمل مجلد screens داخل lib، وأنشئ داخله ملفين:

my_app

lib

main.dart

screens

auth_page.dart
Login & Sign Up

profile_page.dart
Account Information

android

pubspec.yaml

رح يكون عنا ثلاثة ملفات، وكل ملف إله وظيفة محددة.

2. ملف lib/main.dart
افتح الملف القديم، اضغط Cmd + A، واستبدل محتواه بالكامل بهذا الكود:


import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/auth_page.dart';

void main() {
  runApp(const PhysiotherapyApp());
}

class PhysiotherapyApp extends StatefulWidget {
  const PhysiotherapyApp({super.key});

  @override
  State<PhysiotherapyApp> createState() =>
      _PhysiotherapyAppState();
}

class _PhysiotherapyAppState extends State<PhysiotherapyApp> {
  bool isArabic = false;

  void changeLanguage() {
    setState(() {
      isArabic = !isArabic;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Physiotherapy Facilities',
      debugShowCheckedModeBanner: false,

      locale: Locale(isArabic ? 'ar' : 'en'),

      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],

      localizationsDelegates:
          GlobalMaterialLocalizations.delegates,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF087E76),
        scaffoldBackgroundColor: const Color(0xFFF5FAF9),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 55),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 55),
          ),
        ),
      ),

      home: WelcomePage(
        onChangeLanguage: changeLanguage,
      ),
    );
  }
}

class WelcomePage extends StatelessWidget {
  final VoidCallback onChangeLanguage;

  const WelcomePage({
    super.key,
    required this.onChangeLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    String tr(String en, String ar) {
      return isArabic ? ar : en;
    }

    void openAuthPage(bool isSignUp) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AuthPage(
            isSignUp: isSignUp,
            onChangeLanguage: onChangeLanguage,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: onChangeLanguage,
            icon: const Icon(Icons.language),
            label: Text(isArabic ? 'English' : 'العربية'),
          ),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  const Icon(
                    Icons.monitor_heart_outlined,
                    size: 100,
                    color: Color(0xFF087E76),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Physiotherapy Facilities',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    tr(
                      'Welcome to your physiotherapy platform',
                      'أهلاً بك في نظام العلاج الطبيعي',
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  FilledButton(
                    onPressed: () => openAuthPage(false),
                    child: Text(
                      tr('Log In', 'تسجيل الدخول'),
                    ),
                  ),

                  const SizedBox(height: 15),

                  OutlinedButton(
                    onPressed: () => openAuthPage(true),
                    child: Text(
                      tr('Sign Up', 'إنشاء حساب'),
                    ),
                  ),

                  const SizedBox(height: 25),

                  TextButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            tr(
                              'Support details will be added later.',
                              'سيتم إضافة معلومات الدعم لاحقاً.',
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.headset_mic_outlined),
                    label: Text(
                      tr('Contact Support', 'تواصل مع الدعم'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr('Developed by', 'تم التطوير بواسطة'),
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 4),
              const Text(
                'Harakeh Software',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

3. ملف lib/screens/auth_page.dart
هذا الملف مسؤول عن صفحتي تسجيل الدخول وإنشاء الحساب، بدون رقم الهاتف.


import 'package:flutter/material.dart';
import 'profile_page.dart';

class AuthPage extends StatefulWidget {
  final bool isSignUp;
  final VoidCallback onChangeLanguage;

  const AuthPage({
    super.key,
    required this.isSignUp,
    required this.onChangeLanguage,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {

  final formKey = GlobalKey<FormState>();

  final nationalIdController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  late bool isSignUp;
  bool hidePassword = true;

  @override
  void initState() {
    super.initState();
    isSignUp = widget.isSignUp;
  }

  @override
  void dispose() {
    nationalIdController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  String normalizeDigits(String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';

    for (int i = 0; i < 10; i++) {
      value = value.replaceAll(arabic[i], '$i');
      value = value.replaceAll(persian[i], '$i');
    }

    return value.trim();
  }

  @override
  Widget build(BuildContext context) {

    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    String tr(String en, String ar) {
      return isArabic ? ar : en;
    }

    void showMessage(String message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: widget.onChangeLanguage,
            icon: const Icon(Icons.language),
            label: Text(isArabic ? 'English' : 'العربية'),
          ),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),

              child: Form(
                key: formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    Icon(
                      isSignUp
                          ? Icons.person_add_alt_1_outlined
                          : Icons.person_outline,
                      size: 85,
                      color: const Color(0xFF087E76),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      isSignUp
                          ? tr('Create Account', 'إنشاء حساب')
                          : tr('Welcome Back', 'أهلاً بعودتك'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      tr(
                        'Enter your account details',
                        'أدخل معلومات حسابك',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 35),

                    // National ID

                    TextFormField(
                      controller: nationalIdController,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,

                      decoration: InputDecoration(
                        labelText: tr(
                          'National ID',
                          'الرقم الوطني',
                        ),
                        prefixIcon: const Icon(
                          Icons.badge_outlined,
                        ),
                      ),

                      validator: (value) {
                        final id = normalizeDigits(value ?? '');

                        if (!RegExp(r'^[0-9]{10}$').hasMatch(id)) {
                          return tr(
                            'Enter a 10-digit National ID',
                            'أدخل الرقم الوطني المكون من 10 أرقام',
                          );
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // Password

                    TextFormField(
                      controller: passwordController,
                      obscureText: hidePassword,
                      autocorrect: false,
                      enableSuggestions: false,

                      decoration: InputDecoration(
                        labelText: tr(
                          'Password',
                          'كلمة المرور',
                        ),

                        prefixIcon: const Icon(Icons.lock_outline),

                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),

                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return tr(
                            'Enter your password',
                            'أدخل كلمة المرور',
                          );
                        }

                        if (isSignUp && value.length < 8) {
                          return tr(
                            'Use at least 8 characters',
                            'استخدم 8 خانات على الأقل',
                          );
                        }

                        return null;
                      },
                    ),

                    // Confirm Password

                    if (isSignUp) ...[
                      const SizedBox(height: 18),

                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: hidePassword,
                        autocorrect: false,
                        enableSuggestions: false,

                        decoration: InputDecoration(
                          labelText: tr(
                            'Confirm Password',
                            'تأكيد كلمة المرور',
                          ),
                          prefixIcon: const Icon(Icons.lock_outline),
                        ),

                        validator: (value) {
                          if (value != passwordController.text) {
                            return tr(
                              'Passwords do not match',
                              'كلمتا المرور غير متطابقتين',
                            );
                          }

                          return null;
                        },
                      ),
                    ],

                    // Forgot Password

                    if (!isSignUp)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: () {
                            showMessage(
                              tr(
                                'Password recovery is not connected yet.',
                                'استعادة كلمة المرور غير متاحة حالياً.',
                              ),
                            );
                          },
                          child: Text(
                            tr(
                              'Forgot Password?',
                              'نسيت كلمة المرور؟',
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 25),

                    // Submit Button

                    FilledButton(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) {
                          return;
                        }

                        if (isSignUp) {

                          // Temporary navigation.
                          // Account creation requires the API.

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProfilePage(
                                nationalId: normalizeDigits(
                                  nationalIdController.text,
                                ),
                                onChangeLanguage:
                                    widget.onChangeLanguage,
                              ),
                            ),
                          );

                        } else {

                          // Login API will be added later.

                          showMessage(
                            tr(
                              'Login server is not connected yet.',
                              'خادم تسجيل الدخول غير متصل حالياً.',
                            ),
                          );
                        }
                      },

                      child: Text(
                        isSignUp
                            ? tr('Continue', 'متابعة')
                            : tr('Log In', 'تسجيل الدخول'),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Switch between Login and Sign Up

                    TextButton(
                      onPressed: () {
                        setState(() {
                          isSignUp = !isSignUp;
                          passwordController.clear();
                          confirmPasswordController.clear();
                          hidePassword = true;
                        });
                      },

                      child: Text(
                        isSignUp
                            ? tr(
                                'Already have an account? Log In',
                                'لديك حساب بالفعل؟ سجل الدخول',
                              )
                            : tr(
                                "Don't have an account? Sign Up",
                                'ليس لديك حساب؟ أنشئ حساباً',
                              ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'Harakeh Software',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

4. ملف lib/screens/profile_page.dart
هذا الملف مسؤول عن استكمال معلومات الحساب، وفيه رقم الهاتف كحقل إلزامي.


import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  final String nationalId;
  final VoidCallback onChangeLanguage;

  const ProfilePage({
    super.key,
    required this.nationalId,
    required this.onChangeLanguage,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  final formKey = GlobalKey<FormState>();

  final phoneController = TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  String normalizeDigits(String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';

    for (int i = 0; i < 10; i++) {
      value = value.replaceAll(arabic[i], '$i');
      value = value.replaceAll(persian[i], '$i');
    }

    return value.trim();
  }

  @override
  Widget build(BuildContext context) {

    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    String tr(String en, String ar) {
      return isArabic ? ar : en;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,

        actions: [
          TextButton.icon(
            onPressed: widget.onChangeLanguage,
            icon: const Icon(Icons.language),
            label: Text(isArabic ? 'English' : 'العربية'),
          ),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),

              child: Form(
                key: formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [

                    const Icon(
                      Icons.manage_accounts_outlined,
                      size: 85,
                      color: Color(0xFF087E76),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      tr(
                        'Complete Your Profile',
                        'استكمال معلومات الحساب',
                      ),
                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      tr(
                        'Please complete your account information.',
                        'يرجى استكمال معلومات حسابك.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 35),

                    // National ID - Read Only

                    TextFormField(
                      initialValue: widget.nationalId,
                      readOnly: true,
                      textDirection: TextDirection.ltr,

                      decoration: InputDecoration(
                        labelText: tr(
                          'National ID',
                          'الرقم الوطني',
                        ),

                        prefixIcon: const Icon(Icons.badge_outlined),
                        suffixIcon: const Icon(Icons.lock_outline),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Required Phone Number

                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,

                      decoration: InputDecoration(
                        labelText: tr(
                          'Phone Number *',
                          'رقم الهاتف *',
                        ),
                        hintText: '07XXXXXXXX',
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),

                      validator: (value) {
                        final phone = normalizeDigits(value ?? '');

                        if (phone.isEmpty) {
                          return tr(
                            'Phone number is required',
                            'رقم الهاتف إلزامي',
                          );
                        }

                        if (!RegExp(
                          r'^(07[0-9]{8}|\+9627[0-9]{8})$',
                        ).hasMatch(phone)) {
                          return tr(
                            'Enter a valid Jordanian phone number',
                            'أدخل رقم هاتف أردنياً صحيحاً',
                          );
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 30),

                    FilledButton(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) {
                          return;
                        }

                        // Save profile API will be added later.

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              tr(
                                'Information validated but not saved. Server is not connected.',
                                'تم التحقق من المعلومات ولكن لم يتم حفظها. الخادم غير متصل.',
                              ),
                            ),
                          ),
                        );
                      },

                      child: Text(
                        tr(
                          'Save Information',
                          'حفظ المعلومات',
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    const Text(
                      'Harakeh Software',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

5. تشغيل التطبيق
إذا كنت أضفت مكتبة اللغات سابقاً، مش ضروري تضيفها مرة ثانية. إذا ما أضفتها، نفّذ:

flutter pub add flutter_localizations --sdk=flutter

احفظ جميع الملفات، ومن الـ Terminal نفّذ:

flutter run -d chrome

6. النتيجة المتوقعة
العربية

Welcome Back
Enter your account details

National ID

Password

Forgot Password?

Log In

Don't have an account? Sign Up

Harakeh Software

Log In
العربية

Create Account
Enter your account details

National ID

Password

Confirm Password

Continue

Already have an account? Log In

Harakeh Software

Sign Up
After Sign Up
العربية

Complete Your Profile
National ID

0000000000

Phone Number *

07XXXXXXXX

Save Information

Harakeh Software

Account Information
7. حالة المشروع حالياً
الوظيفة

الحالة

Welcome Page

جاهزة بالكود

Login Page

جاهزة بالكود

Sign Up Page

جاهزة بالكود

Account Information Page

جاهزة بالكود

Arabic & English

جاهزة بالكود

Input Validation

جاهزة بالكود

National ID Uniqueness

لم تنفذ بعد

Database

لم تنفذ بعد

REST API

لم ينفذ بعد

Authentication

لم ينفذ بعد

ملاحظة: حالياً إحنا بنبني الـ Frontend فقط. الصفحات بتتحقق من صيغة المعلومات، لكنها لا تنشئ حسابات حقيقية ولا تحفظ البيانات. الكود لم أختبره على جهازك، فاستخدم بيانات وهمية للتجربة.

لما نبلش بالـ Python وFastAPI وPostgreSQL، رح نخلي التسجيل وتسجيل الدخول وحفظ المعلومات يشتغلوا فعلياً، ونمنع تكرار الرقم الوطني.

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
استنى بدي ياك تشيل الرقم من التسجيل
وتضيف انه لازم نحط الرقم ك معلومات الحساب فقط
تمام، بنشيل رقم الهاتف (Phone Number) من تسجيل الدخول وإنشاء الحساب، وبنخليه من معلومات الحساب الشخصية الإلزامية بعد إنشاء الحساب.

1. النظام الجديد
المعلومات

Log In

Sign Up

Account Information

National ID

✓

✓

✓

Password

✓

✓

—

Confirm Password

—

✓

—

Phone Number

—

—

✓

يعني المستخدم بنشئ حسابه بالرقم الوطني وكلمة المرور، وبعدها بننقله لصفحة Complete Your Profile لاستكمال معلومات حسابه، ومنها رقم الهاتف.

2. تعديل auth_page.dart
مش محتاج تعيد كتابة الكود كاملاً، فقط احذف الثلاث شغلات التالية:

أولاً: احذف تعريف الـ Controller:

final phoneController = TextEditingController();

ثانياً: احذف هذا السطر من دالة dispose():

phoneController.dispose();

ثالثاً: احذف قسم // Phone number بالكامل:

// Phone number
TextFormField(
  controller: phoneController,
  keyboardType: TextInputType.phone,
  textDirection: TextDirection.ltr,

  decoration: InputDecoration(
    labelText: tr('Phone Number', 'رقم الهاتف'),
    prefixIcon: const Icon(Icons.phone_outlined),
    border: const OutlineInputBorder(),
  ),

  validator: (value) {
    final phone = normalizeDigits(value ?? '');

    if (!RegExp(
      r'^(07[0-9]{8}|\+9627[0-9]{8})$',
    ).hasMatch(phone)) {
      return tr(
        'Enter a valid Jordanian phone number',
        'أدخل رقم هاتف أردنياً صحيحاً',
      );
    }

    return null;
  },
),

const SizedBox(height: 18),

3. آلية التسجيل الجديدة
Sign Up

National ID + Password
Create Account

التحقق من عدم تكرار الرقم الوطني
Complete Your Profile

إضافة رقم الهاتف ومعلومات الحساب
Home Page

الدخول إلى التطبيق

وبالـ Backend لاحقاً رح نخلي استكمال المعلومات إلزامياً قبل السماح للمستخدم باستخدام وظائف التطبيق.

حالياً عدّل صفحة التسجيل فقط، ولسه بدنا نبني صفحة Account Information ونربطها بالـ API والـ Database.

وكمان الرقم الوطني رح يضل UNIQUE، بحيث كل شخص مسموحله حساب واحد فقط.


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
mysql cloud
with no data
ممتاز، بما إن عندك MySQL Cloud، ما بدنا نستخدم PostgreSQL أو ننزل MySQL Server على جهازك. رح نربط الـ Backend مباشرة بقاعدة البيانات الموجودة عندك.

هيك بصير النظام:

Flutter

User Interface
Python + FastAPI

Authentication & Business Logic
MySQL Cloud

Accounts & Patient Data
أول إشي رح نتأكد إن Python قادر يتصل بقاعدة البيانات، وبعدها نعمل جدول الحسابات ونبرمج تسجيل الدخول والخروج.

1. تثبيت المكتبات المطلوبة
افتح الـ Terminal داخل VS Code، وتأكد إنك داخل مجلد my_app، ونفّذ الأوامر التالية:

mkdir -p backend
cd backend
python3 -m venv .venv
source .venv/bin/activate

بعدين نفّذ:

python -m pip install fastapi uvicorn mysql-connector-python python-dotenv argon2-cffi

المكتبة

وظيفتها

fastapi

بناء الـ API

uvicorn

تشغيل السيرفر

mysql-connector-python

ربط Python مع MySQL

python-dotenv

إدارة معلومات الاتصال السرية

argon2-cffi

حماية كلمات المرور باستخدام Hashing

2. معلومات الاتصال بالـ Database
داخل مجلد backend، أنشئ ملفاً اسمه .env.

وحط فيه المعلومات التالية، واستبدل القيم بمعلومات قاعدة البيانات عندك:

DB_HOST=your_host
DB_PORT=3306
DB_USER=your_username
DB_PASSWORD=your_password
DB_NAME=your_database_name
DB_SSL_CA=ca.pem
الـ DB_PORT ممكن يختلف حسب شركة الاستضافة.

أما ca.pem فهي شهادة الاتصال الآمن اللي بتوفرها شركة الاستضافة، إذا كانت بتستخدم شهادة خاصة.

لا تبعثلي كلمة مرور قاعدة البيانات، ولا تحطها داخل كود Flutter.

3. إنشاء ملف الاتصال
داخل backend، أنشئ ملفاً اسمه database.py.

وانسخ فيه الكود التالي:


import os
import mysql.connector
from dotenv import load_dotenv
from pathlib import Path

load_dotenv(Path(__file__).with_name(".env"))


def get_connection():
    config = {
        "host": os.environ["DB_HOST"],
        "port": int(os.environ["DB_PORT"]),
        "user": os.environ["DB_USER"],
        "password": os.environ["DB_PASSWORD"],
        "database": os.environ["DB_NAME"],
        "ssl_verify_cert": True,
        "ssl_verify_identity": True,
        "connection_timeout": 10,
    }

    ca = os.getenv("DB_SSL_CA")
    if ca:
        config["ssl_ca"] = ca

    return mysql.connector.connect(**config)


if __name__ == "__main__":
    try:
        connection = get_connection()
        print("Database connected successfully!")
        connection.close()

    except mysql.connector.Error as error:
        print("Connection failed:", error)

الكود بطلب اتصال آمن ويتحقق من شهادة السيرفر. إعداد الشهادة النهائي بعتمد على مزود الاستضافة عندك. 

dev.mysql.com

4. حماية معلومات الاتصال
أنشئ ملف .gitignore داخل مجلد backend، وحط فيه:

.env
.venv/
__pycache__/
*.pem
*.key
هيك لما ترفع المشروع على GitHub، ما بتنرفع معلومات الاتصال السرية معه.

5. ترتيب الملفات
my_app

android

lib

backend

.venv

.env

.gitignore

database.py

ca.pem
حسب الاستضافة

pubspec.yaml

6. تصميم جدول الحسابات مبدئياً
رح نحتاج جدول users:

CREATE TABLE users (
    user_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    national_id VARCHAR(10) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone_number VARCHAR(15),
    profile_completed BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

لاحظ إني خليت phone_number يقبل NULL، لأنه اتفقنا إن المستخدم بنشئ الحساب أولاً، وبعدين بستكمل معلوماته الشخصية، لكن ما رح نسمحله باستخدام الوظائف الأساسية قبل استكمالها.

والـ UNIQUE على الرقم الوطني بمنع إنشاء حسابين لنفس الرقم.

لسه ما أنشأنا الجدول فعلياً.

بس احكيلي شو اسم الشركة اللي مستضيف عليها الـ MySQL Cloud؟

مثلاً Railway أو Aiven أو AWS أو DigitalOcean أو غيرها.

عشان أشرحلك بالضبط من وين تجيب معلومات الاتصال وشهادة الحماية، ونشغل أول اتصال حقيقي بين التطبيق وقاعدة البيانات.


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
هيك شكلها شو اعمل هسا <
هيك ترتيب ملفاتك صحيح. ضل نجهز معلومات الاتصال ونجرب الاتصال بالـ MySQL Cloud.

1. افتح ملف .env
حط فيه معلومات قاعدة البيانات الخاصة فيك:

DB_HOST=your_host
DB_PORT=3306
DB_USER=your_username
DB_PASSWORD=your_password
DB_NAME=your_database_name
DB_SSL_CA=
استبدل القيم بالمعلومات الموجودة عند شركة استضافة قاعدة البيانات. واترك DB_SSL_CA فارغاً مؤقتاً لحين معرفة متطلبات شهادة الاتصال الآمن.

لا تبعثلي كلمة المرور.

2. أنشئ ملف .gitignore
داخل مجلد backend، أنشئ ملفاً اسمه .gitignore وحط فيه:

.env
.venv/
__pycache__/
*.pem
*.key
هيك لازم يصير ترتيب الملفات:

backend

.venv

.env

database.py

.gitignore
أنشئ هذا الملف

3. افتح Terminal داخل VS Code
نفّذ الأوامر التالية:

cd ~/Desktop/my_app/backend
source .venv/bin/activate

لازم يظهر عندك (.venv) ببداية سطر الـ Terminal.

بعدين نفّذ:

python -m pip install fastapi uvicorn mysql-connector-python python-dotenv argon2-cffi

4. جرّب الاتصال بقاعدة البيانات
python database.py

إذا نجح الاتصال، رح يظهر:

Database connected successfully!

ملاحظة على الصورة
شايف عندك رقم 2 باللون الأصفر بجانب database.py، غالباً عندك تحذيرين من VS Code.

اضغط Cmd + Shift + M حتى تشوف شو هما. ممكن يكون السبب إن VS Code مش مختار بيئة Python الافتراضية .venv.

بس احكيلي شو اسم شركة استضافة الـ MySQL Cloud اللي عندك؟ عشان أساعدك تضبط معلومات الاتصال والشهادة بشكل صحيح، وبعد نجاح الاتصال نبلش بجدول الحسابات وبرمجة تسجيل الدخول والخروج.

(.venv) nashmi@Mac backend % python database.py
/Library/Frameworks/Python.framework/Versions/3.14/Resources/Python.app/Contents/MacOS/Python: can't open file '/Users/nashmi/Desktop/my_app/backend/database.py': [Errno 2] No such file or directory
المشكلة بسيطة، الـ Python شغّال والـ .venv مفعّلة بنجاح، لكن Python مش لاقي ملف database.py داخل مجلد backend.

الخطأ No such file or directory يعني إن الملف غير موجود بالمسار المطلوب، أو اسمه مختلف.

1. تأكد من الملفات الموجودة
اكتب بالـ Terminal:

ls -la

المفروض يظهر عندك:

.venv
.env
.gitignore
database.py
2. تأكد من اسم الملف وموقعه
من داخل VS Code، اكبس بالزر اليمين على ملف database.py واختار Copy Path.

المفروض يكون مساره:

/Users/nashmi/Desktop/my_app/backend/database.py
وتأكد إنك حافظ الملف باستخدام Cmd + S.

3. جرّب تشغيله مرة ثانية
python database.py

هسا نفّذ ls -la وابعثلي النتيجة. عشان نحدد المشكلة بالضبط.

حالياً المشكلة مش بالـ Database ولا بالـ API، المشكلة فقط بالوصول للملف.


---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------



