import '../l10n/app_strings.dart';
import 'models.dart';
import 'seed.dart';

/// 奶茶文案的三语翻译：按 id 索引，中文仍作为种子数据的默认值。
/// 知识点：第 4 章数据模型、第 5 章国际化资源组织。
class _TeaText {
  const _TeaText({
    required this.enName,
    required this.myName,
    required this.enFlavor,
    required this.myFlavor,
    required this.enMeaning,
    required this.myMeaning,
  });

  final String enName;
  final String myName;
  final String enFlavor;
  final String myFlavor;
  final String enMeaning;
  final String myMeaning;
}

const Map<String, _TeaText> _teaTexts = {
  't1': _TeaText(
    enName: 'Jacaranda Cheese Foam',
    myName: 'ဂျာကာရန်ဒါ နို့အမြှုပ်',
    enFlavor:
        'Butterfly-pea cold brew with salted cheese foam — salty first, then sweet.',
    myFlavor:
        'ပဲပန်းရောင် အအေးဖျော်ရည်နှင့် ဆားနို့အမြှုပ် — ပထမ ဆားငန်၊ ပြီးမှ ချို။',
    enMeaning: "Like the evening breeze, softly blowing the day's tiredness away.",
    myMeaning:
        'ညနေခင်း လေညင်းကဲ့သို့ တစ်နေ့တာ ပင်ပန်းမှုကို ညင်သာစွာ လွင့်ပျောက်စေသည်။',
  ),
  't2': _TeaText(
    enName: 'Caramel Pudding Milk Tea',
    myName: 'ကရာမဲလ် ပူဒင် နို့လက်ဖက်ရည်',
    enFlavor: 'Rich caramel, silky pudding, on the sweeter side.',
    myFlavor: 'ကရာမဲလ် အနံ့ပြင်းပြီး ပူဒင် ချောမွေ့ကာ အတော်ချိုသည်။',
    enMeaning:
        "Sweetness is a small reward to yourself — no one's approval needed.",
    myMeaning:
        'အချိုသည် မိမိကိုယ်ကို ပေးသော ဆုလာဘ်ငယ်ဖြစ်သည်၊ ဘယ်သူ့ခွင့်ပြုချက်မှ မလိုပါ။',
  ),
  't3': _TeaText(
    enName: 'Jasmine First Snow',
    myName: 'ဇာစမိန်း ဆီးနှင်း',
    enFlavor: 'Delicate jasmine, barely any milk, a clear sweet finish.',
    myFlavor: 'ဇာစမိန်း အနံ့သန့်ပြီး နို့အနံ့ အလွန်နည်းကာ အဆုံးတွင် ချိုမြိန်မှု ကျန်သည်။',
    enMeaning: 'Some worries feel lighter once you set them down.',
    myMeaning: 'တချို့ စိတ်ပူမှုများကို ခဏထားလိုက်ရင် ပေါ့ပါးလာသည်။',
  ),
  't4': _TeaText(
    enName: 'Osmanthus Rice-Wine Milk',
    myName: 'အော့စမန်သပ်စ် ကောက်ညှင်းဝိုင် နို့',
    enFlavor: 'Sweet osmanthus with a hint of rice wine, warm and smooth.',
    myFlavor:
        'အော့စမန်သပ်စ် အချိုနှင့် ကောက်ညှင်းဝိုင် အနည်းငယ် ရောစပ်ထားပြီး နွေးနွေးနှင့် သောက်ကောင်းသည်။',
    enMeaning: 'May the gentleness of this world catch you safely.',
    myMeaning: 'ဤလောက၏ နူးညံ့မှုက သင့်ကို လုံခြုံစွာ ဖမ်းဆီးပါစေ။',
  ),
  't5': _TeaText(
    enName: 'Brown Sugar Boba Milk',
    myName: 'ကြံသကြားညို ပုလဲ နို့',
    enFlavor: 'Brown sugar streaks the cup, chewy boba, thick milky aroma.',
    myFlavor:
        'ကြံသကြားညို ခွက်နံရံတွင် ကပ်ကာ ပုလဲ ဝါးကောင်းပြီး နို့အနံ့ ပြည့်ဝသည်။',
    enMeaning: "It's okay to go slow — you've already come a long way.",
    myMeaning: 'နှေးနှေးသွားလျှင်လည်း ရပါသည်၊ သင် အဝေးကြီး လျှောက်လာခဲ့ပြီ။',
  ),
  't6': _TeaText(
    enName: 'Green Grape Jasmine Jelly',
    myName: 'စပျစ်သီးစိမ်း ဇာစမိန်း ဂျယ်လီ',
    enFlavor: 'Bright green-grape aroma with smooth jasmine jelly.',
    myFlavor: 'စပျစ်သီးစိမ်း အနံ့ လန်းဆန်းပြီး ဇာစမိန်း ဂျယ်လီ ချောမွေ့သည်။',
    enMeaning: 'Swap the stuffiness inside for one refreshing sip.',
    myMeaning:
        'စိတ်ထဲ ရှိတဲ့ ကြပ်တည်းမှုကို လန်းဆန်းတဲ့ တစ်အိပ်စာ ပြောင်းလိုက်ပါ။',
  ),
  't7': _TeaText(
    enName: 'Taro Boba Milk',
    myName: 'တာရို ပုလဲ နို့',
    enFlavor: 'Silky taro paste, rich milk, gentle on the stomach.',
    myFlavor: 'တာရိုနှစ် ချောမွေ့ပြီး နို့အနံ့ ပြည့်ဝကာ အစာအိမ်ကို နွေးထွေးစေသည်။',
    enMeaning: 'Soft things suit soft moods best.',
    myMeaning: 'နူးညံ့သောအရာများက နူးညံ့သော စိတ်ခံစားချက်နှင့် အသင့်တော်ဆုံးပါ။',
  ),
  't8': _TeaText(
    enName: 'Rose Lychee Sparkle',
    myName: 'နှင်းဆီ လိုက်ချီ ဆိုဒါ',
    enFlavor: 'Uplifting rose aroma, sweet lychee, lightly sparkling.',
    myFlavor:
        'နှင်းဆီ အနံ့ လန်းဆန်းပြီး လိုက်ချီ အချိုနှင့် ပူဖောင်း အနည်းငယ် ပါသည်။',
    enMeaning: 'You deserve a joy that needs no planning.',
    myMeaning:
        'ချက်ချင်း ထွက်သွားလို့ရတဲ့ ပျော်ရွှင်မှုကို သင် ထိုက်တန်ပါသည်။',
  ),
};

String teaName(MilkTea tea, AppStrings s) {
  final t = _teaTexts[tea.id];
  if (t == null) return tea.name;
  return s.t(tea.name, t.enName, t.myName);
}

String teaFlavor(MilkTea tea, AppStrings s) {
  final t = _teaTexts[tea.id];
  if (t == null) return tea.flavor;
  return s.t(tea.flavor, t.enFlavor, t.myFlavor);
}

String teaMeaning(MilkTea tea, AppStrings s) {
  final t = _teaTexts[tea.id];
  if (t == null) return tea.meaning;
  return s.t(tea.meaning, t.enMeaning, t.myMeaning);
}

/// 记录表里只存了中文茶名，这里反查 id 再翻译。
String teaNameFromZh(String zhName, AppStrings s) {
  for (final tea in seedTea) {
    if (tea.name == zhName) return teaName(tea, s);
  }
  return zhName;
}

const Map<String, (String en, String my)> _sugarTexts = {
  '无糖': ('No sugar', 'သကြားမပါ'),
  '三分糖': ('30% sugar', 'သကြား ၃၀%'),
  '五分糖': ('50% sugar', 'သကြား ၅၀%'),
  '七分糖': ('70% sugar', 'သကြား ၇၀%'),
};

String sugarText(String zh, AppStrings s) {
  final t = _sugarTexts[zh];
  if (t == null) return zh;
  return s.t(zh, t.$1, t.$2);
}

const Map<String, (String en, String my)> _ingredientTexts = {
  '蝶豆花': ('Butterfly pea', 'ပဲပန်းရောင် ပန်း'),
  '鲜牛乳': ('Fresh milk', 'နို့လတ်ဆတ်'),
  '咸奶盖': ('Salted cheese foam', 'ဆားနို့အမြှုပ်'),
  '少量蜂蜜': ('A little honey', 'ပျားရည် အနည်းငယ်'),
  '阿萨姆红茶': ('Assam black tea', 'အာသမ် လက်ဖက်ရည်နီ'),
  '手作布丁': ('Handmade pudding', 'ကိုယ်တိုင်လုပ် ပူဒင်'),
  '焦糖酱': ('Caramel sauce', 'ကရာမဲလ် ဆော့စ်'),
  '茉莉绿茶': ('Jasmine green tea', 'ဇာစမိန်း လက်ဖက်စိမ်း'),
  '少量鲜奶': ('A splash of milk', 'နို့လတ် အနည်းငယ်'),
  '冰糖': ('Rock sugar', 'ကျောက်သကြား'),
  '酒酿': ('Rice wine', 'ကောက်ညှင်းဝိုင်'),
  '桂花蜜': ('Osmanthus honey', 'အော့စမန်သပ်စ် ပျားရည်'),
  '小圆子': ('Mini rice balls', 'ကောက်ညှင်းလုံးကလေး'),
  '黑糖': ('Brown sugar', 'ကြံသကြားညို'),
  '木薯珍珠': ('Tapioca pearls', 'ပီလောပီနံ ပုလဲ'),
  '青提': ('Green grapes', 'စပျစ်သီးစိမ်း'),
  '茉莉茶': ('Jasmine tea', 'ဇာစမိန်း လက်ဖက်ရည်'),
  '茶冻': ('Tea jelly', 'လက်ဖက်ဂျယ်လီ'),
  '气泡水': ('Sparkling water', 'ဆိုဒါရည်'),
  '荔浦芋头': ('Lipu taro', 'လီပူ တာရို'),
  '小芋圆': ('Taro balls', 'တာရိုလုံး'),
  '玫瑰糖浆': ('Rose syrup', 'နှင်းဆီ သြဇာရည်'),
  '荔枝果肉': ('Lychee pulp', 'လိုက်ချီ အသား'),
  '苏打水': ('Soda water', 'ဆိုဒါ'),
};

String ingredientText(String zh, AppStrings s) {
  final t = _ingredientTexts[zh];
  if (t == null) return zh;
  return s.t(zh, t.$1, t.$2);
}
