# إعدادات البيئة الأساسية
export THEOS=/var/mobile/theos

# استهداف معمارية 64-بت فقط (الأجهزة الحديثة)
ARCHS = arm64

# استهداف إصدار iOS حديث لضمان الاستقرار (يمكنك تغييره إلى 14.0 أو 15.0)
TARGET = iphone:clang:latest:14.0

# تعطيل وضع التصحيح لتقليل الحجم وتسريع الأداء
DEBUG = 0
FINALPACKAGE = 1
FOR_RELEASE = 1

# تضمين الملفات المشتركة
include $(THEOS)/makefiles/common.mk

# اسم الأداة
TWEAK_NAME = App

# المكتبات المطلوبة (Frameworks) - تم الاحتفاظ بها كما هي لأنها ضرورية للرسومات والشبكة
App_FRAMEWORKS = IOKit UIKit Foundation Security QuartzCore CoreGraphics CoreText AVFoundation Accelerate GLKit SystemConfiguration GameController Metal MetalKit

# إعدادات المترجم (Compiler Flags)
# تم إضافة -std=gnu++17 لأنه أفضل للمكتبات الحديثة مثل ImGui
# تم إضافة -DJAILBREAK=0 لتعريف الكود بأن البيئة ليست جلبريك (إذا كان الكود يدعم ذلك)
App_CCFLAGS = -w -std=gnu++17 -fno-rtti -fno-exceptions -DNDEBUG -Wno-module-import-in-extern-c -DJAILBREAK=0

# مسارات التضمين (Include Paths) - تم ترتيبها وتوضيحها
App_CFLAGS = -w -fobjc-arc \
    -Wno-deprecated-declarations \
    -Wno-unused-variable \
    -Wno-unused-value \
    -Wno-format-security \
    -I. \
    -I./AFNetworking \
    -I./CocoaAsyncSocket \
    -I./Core \
    -I./Core/Categories \
    -I./Core/Mime \
    -I./Core/Responses \
    -I./EasyAES \
    -I./MBProgressHUD \
    -I./SAMKeychain \
    -I./SCLAlertView \
    -I./UDID \
    -I./ESP \
    -I./ESP/imgui

# ملفات المصدر (Source Files)
# استخدام wildcard لجمع كل الملفات المطلوبة
App_FILES = $(wildcard *.mm) \
            $(wildcard *.m) \
            $(wildcard ESP/*.mm) \
            $(wildcard ESP/*.m) \
            $(wildcard ESP/*.cpp) \
            $(wildcard ESP/imgui/*.mm) \
            $(wildcard ESP/imgui/*.cpp) \
            $(wildcard SDK/*.cpp) \
            $(wildcard ESP/防禁令/*.mm) \
            $(wildcard ESP/HOST/*.m)

# إعدادات الرابط (Linker Flags) - مهمة جداً لمنع الكراش في نسخ بدون جلبريك
# -Wl,-segalign,4000: يساعد في توافق الذاكرة
App_LDFLAGS += -Wl,-segalign,4000

# تضمين ملف بناء الـ Tweak
include $(THEOS_MAKE_PATH)/tweak.mk

# خطوة ما بعد التثبيت (يمكن حذفها في بيئة GitHub Actions أو بدون جلبريك)
after-install::
	install.exec "killall -9 PUBG MOBILE" || true
