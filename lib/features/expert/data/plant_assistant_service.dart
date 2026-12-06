import '../models/plant_assistant_message.dart';

class PlantAssistantService {
  String? getInputValidationIssue(
    String question, {
    List<PlantAssistantMessage> conversation = const [],
  }) {
    final text = question.trim();

    if (!RegExp(r'[\p{L}]', unicode: true).hasMatch(text)) {
      return 'invalid';
    }

    final normalized = text.toLowerCase();

    if (_containsAny(normalized, [
      'hello',
      'hi',
      'hey',
      'salam',
      'assalam',
      'thank',
      'thanks',
      'jazak',
      'what can you do',
      'who are you',
      'help',
      'السلام علیکم',
      'وعلیکم السلام',
      'سلام',
      'ہیلو',
      'شکریہ',
      'جزاک',
      'آپ کون ہیں',
      'آپ کیا کر سکتے ہیں',
    ])) {
      return null;
    }

    bool hasPlantTopic(String value) {
      return RegExp(
            r'\b(tomato|plant|plants|leaf|leaves|stem|stems|root|roots|soil|'
            r'garden|gardening|crop|crops|disease|blight|septoria|'
            r'bacterial spot|target spot|leaf mold|mosaic|mite|mites|'
            r'pest|pests|whitefly|whiteflies|watering|water|irrigation|'
            r'yellow|yellowing|wilting|wilt|drooping|spots|spot|'
            r'fertilizer|fertiliser|nutrient|compost|pruning|'
            r'photosynthesis|transplant|fungus|fungal|insect|insects)\b',
            caseSensitive: false,
          ).hasMatch(value) ||
          _containsAny(value, [
            'ٹماٹر',
            'پودا',
            'پودے',
            'پودوں',
            'پتا',
            'پتے',
            'پتوں',
            'تنا',
            'تنے',
            'جڑ',
            'جڑیں',
            'مٹی',
            'باغ',
            'باغبانی',
            'فصل',
            'فصلیں',
            'بیماری',
            'جھلساؤ',
            'دھبہ',
            'دھبے',
            'کیڑا',
            'کیڑے',
            'سفید مکھی',
            'پانی',
            'آبپاشی',
            'پیلا',
            'پیلی',
            'پیلاہٹ',
            'مرجھا',
            'مرجھانا',
            'کھاد',
            'غذائیت',
            'پھپھوندی',
            'فنگس',
            'وائرس',
            'پتوں کا مڑنا',
            'پتے مڑ',
            'پتے سکڑ',
          ]);
    }

    if (hasPlantTopic(text)) return null;

    // Permit short follow-up questions when the conversation already
    // contains a plant-health topic.
    if (conversation.any((message) => hasPlantTopic(message.text))) {
      return null;
    }

    return 'unrelated';
  }

  String getReply(
    String question, {
    List<PlantAssistantMessage> conversation = const [],
    String localeName = 'en',
  }) {
    final text = question.toLowerCase().trim();

    if (text.isEmpty) {
      return 'Please describe the problem you are noticing on your tomato plant.';
    }

    final contextText = _buildContext(text, conversation);

    if (localeName.toLowerCase().startsWith('ur')) {
      return _getUrduReply(text, contextText);
    }

    if (RegExp(r'\b(hello|hi|hey|salam|assalam)\b').hasMatch(text)) {
      return 'Hello! I am the PlantPulse Plant Assistant. I can help with tomato leaf diseases, plant care, watering, and prevention. What is happening to your plant?';
    }

    if (_containsAny(text, ['thank', 'thanks', 'jazak'])) {
      return 'You are welcome! Keep monitoring your plant, and feel free to describe any new symptoms you notice.';
    }

    if (_containsAny(text, ['what can you do', 'help', 'who are you'])) {
      return 'I provide automated, general tomato plant-care guidance. You can ask about leaf spots, yellowing, wilting, pests, watering, or any of the ten disease categories supported by the PlantPulse model. I cannot replace a qualified agricultural expert.';
    }

    // Use the current message and relevant previous symptom description.
    if (_hasConcentricRings(contextText) &&
        _containsAny(contextText, [
          'older leaves',
          'lower leaves',
          'old leaves',
        ]) &&
        _containsAny(contextText, ['brown', 'dark'])) {
      return 'Small dark-brown spots with concentric rings that begin on older leaves are consistent with early blight. Target spot can produce similar ring-shaped lesions, so symptoms alone cannot confirm which disease is present. Check whether the spots have a yellow halo and whether similar lesions appear on stems or fruit. Remove severely affected leaves with clean tools, keep foliage dry, and improve airflow. A clear photo of both sides of an affected leaf would help with further assessment.';
    }

    if (_containsAny(contextText, ['early blight', 'early_blight'])) {
      return 'Early blight commonly causes brown, target-like spots with concentric rings, often on older leaves first. Remove badly affected leaves, avoid wetting foliage, improve airflow, and avoid working with plants while they are wet. Confirm the diagnosis before choosing a treatment because other leaf diseases can look similar.';
    }

    if (_containsAny(contextText, ['late blight', 'late_blight'])) {
      return 'Late blight can develop quickly in cool, humid conditions. Look for spreading, water-soaked or dark lesions; pale growth may appear on the underside of leaves in humid weather. Isolate affected plants where practical, avoid overhead watering, and seek prompt local agricultural advice if you suspect late blight.';
    }

    if (_containsAny(contextText, ['bacterial spot', 'bacterial_spot'])) {
      return 'Bacterial spot may cause small, dark, water-soaked lesions on leaves and sometimes raised spots on fruit. Avoid handling wet plants, reduce leaf wetness, remove severely affected plant material, and clean tools. Do not compost diseased material unless your local composting guidance confirms it is safe.';
    }

    if (_containsAny(contextText, ['leaf mold', 'leaf_mold'])) {
      return 'Tomato leaf mold is often associated with high humidity and poor airflow. Yellow patches may appear on the upper leaf surface, with olive or greyish growth underneath. Improve ventilation, space plants appropriately, and water near the soil rather than over the leaves.';
    }

    if (_containsAny(contextText, ['septoria', 'septoria_leaf_spot'])) {
      return 'Septoria leaf spot often produces many small, circular spots with pale or grey centres and darker edges, usually beginning on lower leaves. Remove affected leaves, keep foliage dry, improve airflow, and avoid moving contaminated plant debris around the garden.';
    }

    if (_containsAny(contextText, ['spider mite', 'spider_mites', 'mites'])) {
      return 'Spider mites are tiny pests that can cause fine pale stippling, yellowing, and sometimes delicate webbing under leaves. Inspect leaf undersides closely. Reduce dust and plant stress, and seek locally approved pest-management advice if the infestation is spreading.';
    }

    if (_containsAny(contextText, ['target spot', 'target_spot'])) {
      return 'Target spot can cause brown lesions with concentric rings and may resemble early blight. Check several leaves, including their undersides, and consider the pattern of spread. Keep foliage dry, improve airflow, and use a confirmed diagnosis before selecting a treatment.';
    }

    if (_containsAny(contextText, [
      'yellow leaf curl',
      'yellow_leaf_curl',
      'tylcv',
      'leaf curl virus',
    ])) {
      return 'Tomato yellow leaf curl virus can cause upward leaf curling, yellowing, smaller leaves, and stunted growth. Whiteflies can spread this virus. Inspect plants for whiteflies, remove severely affected plants according to local guidance, and use locally recommended measures to manage the insect vector.';
    }

    if (_containsAny(contextText, [
      'tomato mosaic',
      'tomato_mosaic',
      'mosaic virus',
    ])) {
      return 'Tomato mosaic virus may cause mottled light and dark green patterns, leaf distortion, and reduced growth. Avoid handling plants unnecessarily, clean tools and hands, and remove confirmed infected plants according to local guidance. There is no curative treatment for a virus-infected plant.';
    }

    if (_containsAny(contextText, ['healthy', 'healthy plant'])) {
      return 'A healthy tomato plant generally has firm stems, consistent green growth, and no spreading lesions or unusual distortion. Continue monitoring leaves, water consistently at soil level, provide suitable sunlight, and maintain airflow.';
    }

    if (_containsAny(contextText, [
      'water',
      'watering',
      'irrigation',
      'thirsty',
    ])) {
      return 'Water tomato plants deeply near the soil and let the soil condition guide the next watering. Avoid keeping the roots waterlogged and try to keep leaves dry. The amount and frequency depend on temperature, soil, container size, and plant growth.';
    }

    if (_containsAny(text, ['yellow']) &&
        !_containsAny(text, [
          'yellow leaves',
          'leaves yellow',
          'yellowing',
          'yellow leaf curl',
          'yellow_leaf_curl',
        ])) {
      return 'When you say yellow, do you mean your tomato leaves are turning yellow? If so, are the older lower leaves affected or the newer upper leaves? Please also mention whether you see spots, curling, or insects.';
    }

    if (_containsAny(contextText, [
      'yellow leaves',
      'leaves yellow',
      'yellowing',
    ])) {
      return 'Yellow leaves can result from several causes, including watering problems, nutrient imbalance, pests, or disease. Are the older lower leaves yellow, or the newer upper leaves? Also check whether you see spots, curling, or insects underneath the leaves.';
    }

    if (_containsAny(contextText, [
      'fertilizer',
      'fertiliser',
      'nutrient',
      'feeding',
    ])) {
      return 'Tomatoes need balanced nutrition, but excess fertilizer can cause problems too. Follow the label of a fertilizer suitable for tomatoes and your growing conditions. If you describe the leaf symptoms and growing setup, I can help you think through possible nutrient issues.';
    }

    if (_containsAny(contextText, [
      'prevent',
      'prevention',
      'protect',
      'stop disease',
    ])) {
      return 'Useful prevention habits include spacing plants for airflow, watering at soil level, removing diseased leaves with clean tools, rotating tomato crops where possible, controlling weeds, and checking plants regularly. Avoid reusing contaminated plant debris.';
    }

    if (_containsAny(contextText, [
      'spots',
      'spot on',
      'brown leaves',
      'brown spots',
    ])) {
      return 'Leaf spots can have several causes, including early blight, Septoria, bacterial spot, and target spot. Please describe the spots: are they small or large, do they have rings, and are they mainly on older or newer leaves? A clear photo can help, but visual symptoms alone may not confirm the cause.';
    }

    if (_containsAny(contextText, ['wilting', 'wilt', 'drooping'])) {
      return 'Wilting may be caused by dry soil, waterlogged roots, heat stress, root damage, or disease. Check soil moisture first and inspect the stem and lower leaves. Is the plant recovering in the evening, or does it remain wilted overnight?';
    }

    return 'I am not confident enough to answer that accurately yet. Please tell me which plant part is affected, what the symptoms look like, and when they started. For serious or rapidly spreading problems, consult a local agricultural extension service or qualified plant-health expert.';
  }

  String _getUrduReply(String text, String contextText) {
    bool has(List<String> terms) => _containsAny(contextText, terms);

    if (text.isEmpty) {
      return 'براہ کرم اپنے ٹماٹر کے پودے کے مسئلے اور اس کی علامات کی وضاحت کریں۔';
    }

    if (has(['السلام علیکم', 'وعلیکم السلام', 'سلام', 'ہیلو'])) {
      return 'وعلیکم السلام! میں PlantPulse کا Plant Assistant ہوں۔ میں ٹماٹر کے پتوں کی بیماریوں، پودوں کی دیکھ بھال، پانی دینے اور بیماریوں سے بچاؤ کے بارے میں عمومی رہنمائی دے سکتا ہوں۔ آپ کے پودے کو کیا مسئلہ درپیش ہے؟';
    }

    if (has(['شکریہ', 'جزاک', 'مہربانی'])) {
      return 'آپ کا خیرمقدم ہے! اپنے پودے کی نگرانی جاری رکھیں۔ اگر کوئی نئی علامت ظاہر ہو تو اس کی وضاحت ضرور کریں۔';
    }

    if (has(['آپ کیا کر سکتے ہیں', 'آپ کون ہیں', 'مدد کریں', 'رہنمائی'])) {
      return 'میں ٹماٹر کے پودوں کی دیکھ بھال کے بارے میں خودکار اور عمومی رہنمائی فراہم کرتا ہوں۔ آپ پتوں کے دھبوں، پیلاہٹ، مرجھانے، کیڑوں، پانی دینے اور PlantPulse کے معاونت یافتہ بیماریوں کے بارے میں پوچھ سکتے ہیں۔ میری رہنمائی کسی مستند زرعی ماہر یا تصدیق شدہ تشخیص کا متبادل نہیں ہے۔';
    }

    if (has(['concentric rings', 'concentric ring', 'target-like rings']) &&
        has([
          'older leaves',
          'lower leaves',
          'old leaves',
          'پرانے پتے',
          'نچلے پتے',
        ]) &&
        has(['brown', 'dark', 'بھورے', 'گہرے', 'سیاہ'])) {
      return 'پتوں پر چھوٹے گہرے بھورے دھبے جن میں حلقہ نما دائرے ہوں اور جو پہلے پرانے پتوں پر ظاہر ہوں، ابتدائی جھلساؤ (Early blight) کی علامت ہو سکتے ہیں۔ ٹارگٹ اسپاٹ (Target spot) میں بھی ایسے دھبے بن سکتے ہیں، اس لیے صرف علامات سے بیماری کی حتمی تصدیق نہیں کی جا سکتی۔ دیکھیں کہ دھبوں کے گرد پیلا حلقہ ہے یا نہیں اور کیا تنے یا پھل پر بھی ایسے نشان ہیں۔ شدید متاثرہ پتے صاف اوزار سے ہٹا دیں، پتوں کو گیلا ہونے سے بچائیں اور پودوں کے درمیان ہوا کی آمدورفت بہتر رکھیں۔';
    }

    if (has([
      'early blight',
      'early_blight',
      'ابتدائی جھلساؤ',
      'ابتدائی بلائٹ',
    ])) {
      return 'ابتدائی جھلساؤ (Early blight) میں عموماً پتوں پر بھورے دھبے بنتے ہیں جن میں نشانے جیسے گول حلقے دکھائی دے سکتے ہیں۔ یہ بیماری اکثر پہلے پرانے پتوں کو متاثر کرتی ہے۔ شدید متاثرہ پتے ہٹا دیں، پتوں پر براہ راست پانی ڈالنے سے گریز کریں اور پودوں کے درمیان ہوا کی آمدورفت بہتر بنائیں۔ علاج منتخب کرنے سے پہلے بیماری کی درست شناخت ضروری ہے۔';
    }

    if (has([
      'late blight',
      'late_blight',
      'پچھتاوا جھلساؤ',
      'دیر سے جھلساؤ',
      'لیٹ بلائٹ',
    ])) {
      return 'دیر سے جھلساؤ (Late blight) ٹھنڈے اور مرطوب موسم میں تیزی سے پھیل سکتا ہے۔ پتوں پر پانی میں بھیگے ہوئے یا گہرے رنگ کے پھیلتے ہوئے دھبے نظر آ سکتے ہیں۔ مرطوب موسم میں پتوں کی نچلی سطح پر ہلکی تہہ بھی بن سکتی ہے۔ متاثرہ پودوں کو ممکن ہو تو الگ رکھیں، اوپر سے پانی دینے سے گریز کریں اور فوری طور پر مقامی زرعی ماہر سے مشورہ کریں۔';
    }

    if (has([
      'bacterial spot',
      'bacterial_spot',
      'بیکٹیریل اسپاٹ',
      'بیکٹیریا کے دھبے',
    ])) {
      return 'بیکٹیریل اسپاٹ میں پتوں پر چھوٹے، گہرے اور پانی میں بھیگے ہوئے دھبے بن سکتے ہیں۔ پھل پر بھی ابھرے ہوئے دھبے ظاہر ہو سکتے ہیں۔ گیلے پودوں کو چھونے سے گریز کریں، پتوں کو خشک رکھیں، شدید متاثرہ حصے ہٹا دیں اور اوزار صاف کریں۔ متاثرہ مواد کو کھاد میں شامل نہ کریں جب تک مقامی رہنمائی اس کی اجازت نہ دے۔';
    }

    if (has(['leaf mold', 'leaf_mold', 'لیف مولڈ', 'پتوں کی پھپھوندی'])) {
      return 'ٹماٹر کے پتوں کی پھپھوندی (Leaf mold) عموماً زیادہ نمی اور ہوا کی کم آمدورفت میں پیدا ہوتی ہے۔ پتے کی اوپری سطح پر پیلے دھبے اور نچلی سطح پر زیتونی یا سرمئی تہہ دکھائی دے سکتی ہے۔ پودوں کے درمیان مناسب فاصلہ رکھیں، ہوا کی آمدورفت بہتر بنائیں اور پانی مٹی میں دیں، پتوں پر نہیں۔';
    }

    if (has([
      'septoria',
      'septoria_leaf_spot',
      'سیپٹوریا',
      'سیپٹوریا کے دھبے',
    ])) {
      return 'سیپٹوریا لیف اسپاٹ میں عموماً چھوٹے گول دھبے بنتے ہیں جن کے درمیان کا حصہ ہلکا یا سرمئی اور کنارے گہرے ہوتے ہیں۔ یہ بیماری اکثر نچلے پتوں سے شروع ہوتی ہے۔ متاثرہ پتے ہٹا دیں، پتوں کو خشک رکھیں، ہوا کی آمدورفت بہتر بنائیں اور متاثرہ پودوں کا ملبہ دوسری جگہ منتقل نہ کریں۔';
    }

    if (has([
      'spider mite',
      'spider_mites',
      'mites',
      'مکڑی کے کیڑے',
      'سرخ مکڑی',
      'مائٹس',
    ])) {
      return 'اسپائیڈر مائٹس بہت چھوٹے کیڑے ہیں جو پتوں پر باریک ہلکے رنگ کے نقطے، پیلاہٹ اور کبھی باریک جالا پیدا کر سکتے ہیں۔ پتوں کی نچلی سطح غور سے دیکھیں۔ گرد کم رکھیں اور پودے کو مناسب پانی دیں۔ اگر کیڑوں کی تعداد بڑھ رہی ہو تو مقامی طور پر منظور شدہ طریقہ علاج کے بارے میں زرعی ماہر سے مشورہ کریں۔';
    }

    if (has(['target spot', 'target_spot', 'ٹارگٹ اسپاٹ', 'نشانے جیسے دھبے'])) {
      return 'ٹارگٹ اسپاٹ میں پتوں پر بھورے دھبے بن سکتے ہیں جن میں گول حلقے دکھائی دیتے ہیں۔ یہ ابتدائی جھلساؤ جیسا بھی نظر آ سکتا ہے۔ کئی پتوں کی اوپری اور نچلی سطح کا جائزہ لیں اور بیماری کے پھیلاؤ کو دیکھیں۔ پتوں کو خشک رکھیں، ہوا کی آمدورفت بہتر بنائیں اور علاج سے پہلے درست تشخیص کروائیں۔';
    }

    if (has([
      'yellow leaf curl',
      'yellow_leaf_curl',
      'tylcv',
      'leaf curl virus',
      'پیلا لیف کرل',
      'پتوں کا مڑنا',
      'پتے مڑ رہے',
    ])) {
      return 'ٹماٹر کا یلو لیف کرل وائرس (Yellow leaf curl virus) پتوں کو اوپر کی طرف موڑ سکتا ہے۔ پتے پیلے، چھوٹے ہو سکتے ہیں اور پودے کی بڑھوتری رک سکتی ہے۔ سفید مکھی اس وائرس کو پھیلا سکتی ہے۔ پتوں کے نیچے سفید مکھی کی موجودگی دیکھیں اور مقامی زرعی رہنمائی کے مطابق متاثرہ پودوں اور کیڑوں کا انتظام کریں۔';
    }

    if (has([
      'tomato mosaic',
      'tomato_mosaic',
      'mosaic virus',
      'ٹماٹر موزیک',
      'موزیک وائرس',
    ])) {
      return 'ٹماٹر موزیک وائرس سے پتوں پر ہلکے اور گہرے سبز رنگ کے ملے جلے نقش، پتوں کی بگڑی ہوئی شکل اور کمزور بڑھوتری پیدا ہو سکتی ہے۔ پودوں کو غیر ضروری طور پر چھونے سے گریز کریں، ہاتھ اور اوزار صاف رکھیں اور تصدیق شدہ متاثرہ پودوں کے بارے میں مقامی زرعی رہنمائی پر عمل کریں۔ وائرس سے متاثرہ پودے کا کوئی یقینی شفا بخش علاج نہیں ہے۔';
    }

    if (has(['healthy', 'healthy plant', 'صحت مند', 'ٹھیک ہے'])) {
      return 'صحت مند ٹماٹر کے پودے کے تنے مضبوط، پتے مناسب سبز اور بڑھوتری معمول کے مطابق ہوتی ہے۔ پتوں پر پھیلتے ہوئے دھبوں یا غیر معمولی تبدیلیوں کی نگرانی جاری رکھیں، مٹی کی ضرورت کے مطابق پانی دیں، مناسب دھوپ فراہم کریں اور ہوا کی آمدورفت برقرار رکھیں۔';
    }

    if (has(['water', 'watering', 'irrigation', 'پانی', 'آبپاشی', 'پیاسا'])) {
      return 'ٹماٹر کے پودے کو پانی آہستہ اور گہرائی تک مٹی میں دیں۔ اگلی بار پانی دینے سے پہلے مٹی کی نمی دیکھیں۔ جڑوں کو مسلسل پانی میں ڈوبا نہ رہنے دیں اور پتوں کو گیلا کرنے سے گریز کریں۔ پانی کی مقدار اور وقفہ موسم، مٹی، گملے کے سائز اور پودے کی بڑھوتری پر منحصر ہوتا ہے۔';
    }

    if (has([
      'yellow leaves',
      'leaves yellow',
      'yellowing',
      'پیلے پتے',
      'پتے پیلے',
      'پیلاہٹ',
      'پتوں کا پیلا ہونا',
    ])) {
      return 'پتوں کی پیلاہٹ کی کئی وجوہات ہو سکتی ہیں، مثلاً پانی کی کمی یا زیادتی، غذائی اجزا کی کمی، کیڑے یا بیماری۔ کیا پہلے پرانے نچلے پتے پیلے ہو رہے ہیں یا نئے اوپری پتے؟ یہ بھی بتائیں کہ پتوں پر دھبے، مڑاؤ یا کیڑے نظر آ رہے ہیں یا نہیں۔';
    }

    if (has([
      'fertilizer',
      'fertiliser',
      'nutrient',
      'feeding',
      'کھاد',
      'غذائی اجزا',
    ])) {
      return 'ٹماٹر کے پودوں کو متوازن غذائیت درکار ہوتی ہے، لیکن ضرورت سے زیادہ کھاد بھی نقصان پہنچا سکتی ہے۔ ٹماٹر کے لیے موزوں کھاد استعمال کریں اور اس کے لیبل پر دی گئی ہدایات پر عمل کریں۔ اگر آپ پتوں کی علامات اور پودے کے ماحول کی وضاحت کریں تو غذائی مسئلے کے ممکنہ اسباب سمجھنے میں مدد مل سکتی ہے۔';
    }

    if (has([
      'prevent',
      'prevention',
      'protect',
      'stop disease',
      'بچاؤ',
      'روک تھام',
      'بیماری سے بچائیں',
    ])) {
      return 'بیماریوں سے بچاؤ کے لیے پودوں کے درمیان مناسب فاصلہ رکھیں، پانی مٹی میں دیں، متاثرہ پتے صاف اوزار سے ہٹائیں، ممکن ہو تو فصلوں کی تبدیلی کریں، جڑی بوٹیاں قابو میں رکھیں اور پودوں کا باقاعدگی سے معائنہ کریں۔ متاثرہ پودوں کا ملبہ دوبارہ استعمال کرنے سے گریز کریں۔';
    }

    if (has([
      'spots',
      'spot on',
      'brown leaves',
      'brown spots',
      'دھبے',
      'دھبہ',
      'بھورے نشان',
      'بھورے دھبے',
    ])) {
      return 'پتوں پر دھبے کئی وجوہات سے ہو سکتے ہیں، مثلاً ابتدائی جھلساؤ، سیپٹوریا، بیکٹیریل اسپاٹ یا ٹارگٹ اسپاٹ۔ براہ کرم بتائیں کہ دھبے چھوٹے ہیں یا بڑے؟ کیا ان میں گول حلقے ہیں؟ کیا یہ زیادہ تر پرانے پتوں پر ہیں یا نئے پتوں پر؟ واضح تصویر سے مزید مدد مل سکتی ہے، لیکن صرف تصویر سے ہر بیماری کی حتمی تصدیق ممکن نہیں۔';
    }

    if (has([
      'wilting',
      'wilt',
      'drooping',
      'مرجھا',
      'مرجھانا',
      'لٹک',
      'جھک رہے',
    ])) {
      return 'پودے کا مرجھانا خشک مٹی، جڑوں میں زیادہ پانی، شدید گرمی، جڑوں کے نقصان یا بیماری کی وجہ سے ہو سکتا ہے۔ پہلے مٹی کی نمی چیک کریں اور تنے اور نچلے پتوں کا معائنہ کریں۔ کیا شام کے وقت پودا دوبارہ تروتازہ ہو جاتا ہے یا رات بھر مرجھایا رہتا ہے؟';
    }

    return 'میں ابھی اس سوال کا درست جواب دینے کے لیے کافی پُراعتماد نہیں ہوں۔ براہ کرم بتائیں کہ پودے کا کون سا حصہ متاثر ہے، علامات کیسی دکھائی دیتی ہیں اور یہ مسئلہ کب شروع ہوا۔ اگر مسئلہ تیزی سے پھیل رہا ہے تو مقامی زرعی توسیعی مرکز یا مستند پودوں کے ماہر سے مشورہ کریں۔';
  }

  String _buildContext(
    String question,
    List<PlantAssistantMessage> conversation,
  ) {
    if (conversation.isEmpty) return question;

    // Find the latest assistant response.
    var assistantIndex = -1;

    for (var i = conversation.length - 1; i >= 0; i--) {
      if (!conversation[i].isUser) {
        assistantIndex = i;
        break;
      }
    }

    if (assistantIndex == -1) return question;

    final previousAssistantReply =
        conversation[assistantIndex].text.toLowerCase();

    // Only carry context forward when the assistant asked for clarification.
    final askedForDetails = _containsAny(previousAssistantReply, [
      'please describe',
      'describe the spots',
      'what symptoms',
      'which plant part',
      'are the older',
      'do they have',
      'when did they start',
      'check whether',
      'کیا آپ بتا سکتے ہیں',
      'براہ کرم بتائیں',
      'کیا پرانے',
      'کیا نئے',
      'دھبے کیسے',
      'علامات کی وضاحت',
      'کب شروع',
    ]);

    if (!askedForDetails) return question;

    // Find the user's message that preceded that clarification.
    for (var i = assistantIndex - 1; i >= 0; i--) {
      if (conversation[i].isUser) {
        return '${conversation[i].text.toLowerCase()} $question';
      }
    }

    return question;
  }

  bool _hasConcentricRings(String text) {
    return _containsAny(text, [
      'concentric rings',
      'concentric ring',
      'target-like rings',
      'rings',
    ]);
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any(text.contains);
  }
}
