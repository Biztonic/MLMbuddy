package com.example.m3expressive.data

data class ObjectionItem(
    val id: String,
    val title: String,
    val category: String,
    val keyPrinciple: String,
    val englishScript: String,
    val hindiScript: String,
    val localizedTitles: Map<AppLanguage, String> = emptyMap(),
    val localizedPrinciples: Map<AppLanguage, String> = emptyMap(),
    val localizedScripts: Map<AppLanguage, String> = emptyMap()
) {
    fun titleFor(lang: AppLanguage): String = when (lang) {
        AppLanguage.ENGLISH -> title
        else -> localizedTitles[lang] ?: localizedTitles[AppLanguage.HINDI] ?: title
    }

    fun principleFor(lang: AppLanguage): String = when (lang) {
        AppLanguage.ENGLISH -> keyPrinciple
        else -> localizedPrinciples[lang] ?: localizedPrinciples[AppLanguage.HINDI] ?: keyPrinciple
    }

    fun scriptFor(lang: AppLanguage): String = when (lang) {
        AppLanguage.ENGLISH -> englishScript
        AppLanguage.HINDI -> hindiScript
        else -> localizedScripts[lang] ?: hindiScript
    }

    fun categoryFor(lang: AppLanguage): String {
        return when {
            category.contains("Business", ignoreCase = true) -> AppStrings.get(lang, "cat_business_model")
            category.contains("Pric", ignoreCase = true) -> AppStrings.get(lang, "cat_pricing")
            else -> AppStrings.get(lang, "cat_time_trust")
        }
    }
}

object ObjectionVault {
    val battlecards = listOf(
        ObjectionItem(
            id = "obj_1",
            title = "Is this MLM or a chain system?",
            category = "Business Model",
            keyPrinciple = "Feel, Felt, Found • Direct Distribution vs Middlemen",
            englishScript = "I completely understand why you ask that—in fact, I had the exact same question when I first saw this. But what I discovered is this is a direct manufacturing-to-consumer model. Traditional companies spend 60% on Bollywood ads and wholesalers; here, that 60% is shared with distributors based on real product sales.",
            hindiScript = "मैं आपकी बात बिल्कुल समझता हूँ—जब मैंने पहली बार यह देखा था तो मेरा भी यही सवाल था। लेकिन मैंने समझा कि यह कोई मनी-सर्कुलेशन चेन नहीं, बल्कि डायरेक्ट मैन्युफैक्चरिंग मॉडल है। जो 60% पैसा टीवी विज्ञापनों और होलसेलरों को जाता था, वही पैसा असली प्रोडक्ट बिकने पर डिस्ट्रीब्यूटर्स को मिलता है।",
            localizedTitles = mapOf(
                AppLanguage.HINDI to "क्या यह एमएलएम या चेन सिस्टम है?",
                AppLanguage.MARATHI to "ही MLM किंवा चेन सिस्टीम आहे का?",
                AppLanguage.GUJARATI to "શું આ MLM કે ચેન સિસ્ટમ છે?",
                AppLanguage.KANNADA to "ಇದು MLM ಅಥವಾ ಚೈನ್ ಸಿಸ್ಟಮ್ ಆಗಿದೆಯೇ?",
                AppLanguage.TELUGU to "ఇది MLM లేదా చైన్ సిస్టమ్ అవునా?",
                AppLanguage.TAMIL to "இது MLM அல்லது செயின் சிஸ்டமா?",
                AppLanguage.BENGALI to "এটা কি MLM বা চেইন সিস্টেম?"
            ),
            localizedPrinciples = mapOf(
                AppLanguage.HINDI to "Feel-Felt-Found • डायरेक्ट वितरण बनाम बिचौलिये",
                AppLanguage.MARATHI to "Feel-Felt-Found • थेट वितरण मॉडेल",
                AppLanguage.GUJARATI to "Feel-Felt-Found • ડાયરેક્ટ વિતરણ મોડલ",
                AppLanguage.KANNADA to "Feel-Felt-Found • ನೇರ ವಿತರಣೆ ವ್ಯವಸ್ಥೆ",
                AppLanguage.TELUGU to "Feel-Felt-Found • డైరెక్ట్ డిస్ట్రిబ్యూషన్ మోడల్",
                AppLanguage.TAMIL to "Feel-Felt-Found • நேரடி விநியோக முறை",
                AppLanguage.BENGALI to "Feel-Felt-Found • ডাইরেক্ট ডিস্ট্রিবিউশন মডেল"
            ),
            localizedScripts = mapOf(
                AppLanguage.MARATHI to "तुमचा प्रश्न अगदी योग्य आहे—मी जेव्हा हे पहिल्यांदा पाहिले तेव्हा मलाही हाच प्रश्न पडला होता. पण मला समजले की ही कोणतीही मनी-चेन नसून डायरेक्ट मॅन्युफॅक्चरिंग मॉडेल आहे. जाहिराती आणि मध्यस्थांवर जाणारा ६०% नफा येथे उत्पादनांच्या विक्रीवर डिस्ट्रीब्यूटर्सना मिळतो.",
                AppLanguage.GUJARATI to "તમારો સવાલ બિલકુલ યોગ્ય છે—મેં પહેલી વાર જોયું ત્યારે મને પણ આ જ લાગ્યું હતું. પરંતુ આ કોઈ મની-ચેન નથી, ડાયરેક્ટ મેન્યુફેક્ચરિંગ મોડલ છે. ટીવી જાહેરાતો અને વચેટિયાઓમાં જતો 60% નફો અહીં અસલી પ્રોડક્ટના વેચાણ પર ડિસ્ટ્રિબ્યુટર્સને મળે છે.",
                AppLanguage.KANNADA to "ನಿಮ್ಮ ಪ್ರಶ್ನೆ ನನಗೆ ಸಂಪೂರ್ಣವಾಗಿ ಅರ್ಥವಾಗುತ್ತದೆ—ಮೊದಲು ನನಗೂ ಇದೇ ಪ್ರಶ್ನೆ ಇತ್ತು. ಆದರೆ ಇದು ಹಣದ ಚೈನ್ ಅಲ್ಲ, ನೇರ ತಯಾರಿಕೆಯಿಂದ ಗ್ರಾಹಕರಿಗೆ ತಲುಪುವ ವ್ಯವಸ್ಥೆ. ಜಾಹೀರಾತು ಮತ್ತು ಮಧ್ಯವರ್ತಿಗಳಿಗೆ ಹೋಗುವ 60% ಹಣವನ್ನು ಇಲ್ಲಿ ನಿಜವಾದ ಉತ್ಪನ್ನ ಮಾರಾಟದ ಮೇಲೆ ವಿತರಕರಿಗೆ ಹಂಚಲಾಗುತ್ತದೆ.",
                AppLanguage.TELUGU to "మీరు ఈ ప్రశ్న ఎందుకు అడుగుతున్నారో నాకు అర్థమైంది—నేను మొదటిసారి చూసినప్పుడు నాకు కూడా ఇదే సందేహం వచ్చింది. కానీ ఇది చైన్ స్కీమ్ కాదు, డైరెక్ట్ డిస్ట్రిబ్యూషన్ మోడల్. ప్రకటనలకు వెళ్ళే 60% ఆదాయం ఇక్కడ నిజమైన ఉత్పత్తి అమ్మకాల ద్వారా డిస్ట్రిబ్యూటర్లకు వస్తుంది.",
                AppLanguage.TAMIL to "நீங்கள் ஏன் இதைக் கேட்கிறீர்கள் என்று புரிகிறது—முதலில் எனக்கும் இதே சந்தேகம் இருந்தது. ஆனால் இது பணச் சங்கிலி அல்ல, நேரடி விற்பனை முறை. விளம்பரங்களுக்குச் செல்லும் 60% லாபம் இங்கு உண்மையான பொருட்கள் விற்பனை மூலம் விநியோகஸ்தர்களுக்குப் பகிரப்படுகிறது.",
                AppLanguage.BENGALI to "আপনার প্রশ্নটি আমি বুঝতে পারছি—প্রথমে আমারও ঠিক একই প্রশ্ন ছিল। কিন্তু আমি দেখেছি এটি কোনো মানি-চেইন নয়, বরং সরাসরি প্রস্তুতকারক থেকে গ্রাহক মডেল। বিজ্ঞাপন ও মধ্যস্বত্বভোগীদের পেছনে যে ৬০% খরচ হতো, সেটাই আসল পণ্য বিক্রির ওপর ডিস্ট্রিবিউটরদের দেওয়া হয়।"
            )
        ),
        ObjectionItem(
            id = "obj_2",
            title = "Products are too expensive compared to market",
            category = "Pricing & Value",
            keyPrinciple = "Cost-Per-Use Breakdown • Concentration & Quality",
            englishScript = "I thought so too at first glance! But when I calculated the cost-per-serving, it's actually much cheaper. Our products are triple-concentrated and certified organic with zero harmful fillers. One bottle lasts 2 to 3 months, saving you money in the long run.",
            hindiScript = "पहली नजर में मुझे भी यही लगा था! लेकिन जब मैंने पर-डे का खर्च निकाला, तो यह बाजार से भी सस्ता पड़ा। ये प्रोडक्ट्स हाई-कॉन्संट्रेटेड और इंटरनेशनल सर्टिफाइड हैं। बाजार का केमिकल प्रोडक्ट 1 महीने चलता है, जबकि यह 2-3 महीने चलता है और हेल्थ भी सुरक्षित रखता है।",
            localizedTitles = mapOf(
                AppLanguage.HINDI to "बाज़ार की तुलना में प्रोडक्ट महंगे हैं",
                AppLanguage.MARATHI to "बाजारपेक्षा उत्पादने महाग वाटतात",
                AppLanguage.GUJARATI to "બજાર કરતાં પ્રોડક્ટ્સ મોંઘા છે",
                AppLanguage.KANNADA to "ಮಾರುಕಟ್ಟೆಗಿಂತ ಉತ್ಪನ್ನಗಳ ಬೆಲೆ ಹೆಚ್ಚು",
                AppLanguage.TELUGU to "మార్కెట్‌తో పోలిస్తే ధర ఎక్కువగా ఉంది",
                AppLanguage.TAMIL to "சந்தையை விட பொருட்கள் விலை அதிகம்",
                AppLanguage.BENGALI to "বাজারের তুলনায় পণ্যের দাম বেশি"
            ),
            localizedPrinciples = mapOf(
                AppLanguage.HINDI to "प्रति-उपयोग लागत • शुद्धता और गुणवत्ता",
                AppLanguage.MARATHI to "प्रति-वापर खर्च • उच्च गुणवत्ता",
                AppLanguage.GUJARATI to "પ્રતિ-ઉપયોગ ખર્ચ • શુદ્ધતા અને ગુણવત્તા",
                AppLanguage.KANNADA to "ಬಳಕೆ ವೆಚ್ಚ ಲೆಕ್ಕಾಚಾರ • ಶುದ್ಧ ಗುಣಮಟ್ಟ",
                AppLanguage.TELUGU to "వాడుక ఖర్చు విశ్లేషణ • స్వచ్ఛమైన నాణ్యత",
                AppLanguage.TAMIL to "பயன்பாட்டுச் செலவு • உயர்ந்த தரம்",
                AppLanguage.BENGALI to "প্রতি ব্যবহারে খরচ • খাঁটি গুণমান"
            ),
            localizedScripts = mapOf(
                AppLanguage.MARATHI to "पहिल्या नजरेत मलाही तसेच वाटले होते! पण जेव्हा मी दररोजचा खर्च काढला तेव्हा ते बाजारापेक्षा स्वस्त पडले. ही उत्पादने कॉन्संट्रेटेड आणि प्रमाणित असल्याने एक बाटली २-३ महिने चालते व आरोग्यही जपते.",
                AppLanguage.GUJARATI to "પહેલી નજરે મને પણ એવું જ લાગ્યું હતું! પણ જ્યારે મેં દૈનિક ઉપયોગનો ખર્ચ ગણ્યો ત્યારે આ બજાર કરતાં પણ સસ્તું પડ્યું. આ પ્રોડક્ટ્સ કોન્સન્ટ્રેટેડ હોવાથી ૨-૩ મહિના ચાલે છે અને સ્વાસ્થ્ય જાળવે છે.",
                AppLanguage.KANNADA to "ಮೊದಲ ನೋಟದಲ್ಲಿ ನನಗೂ ಹಾಗೆಯೇ ಅನಿಸಿತು! ಆದರೆ ಪ್ರತಿದಿನದ ಬಳಕೆಯ ವೆಚ್ಚವನ್ನು ಲೆಕ್ಕ ಹಾಕಿದಾಗ ಇದು ಮಾರುಕಟ್ಟೆಗಿಂತ ಕಡಿಮೆ ವೆಚ್ಚದಾಯಕವಾಗಿದೆ. ಒಂದು ಬಾಟಲಿ 2-3 ತಿಂಗಳು ಬರುತ್ತದೆ.",
                AppLanguage.TELUGU to "మొదట నాకు కూడా అలాగే అనిపించింది! కానీ రోజువారీ వాడుక ఖర్చు లెక్కించినప్పుడు ఇది మార్కెట్ కంటే చవకగా పడుతుంది. ఒక్కో బాటిల్ 2 నుండి 3 నెలల వరకు వస్తుంది.",
                AppLanguage.TAMIL to "முதலில் எனக்கும் அப்படித்தான் தோன்றியது! ஆனால் ஒரு நாள் பயன்பாட்டுச் செலவைக் கணக்கிட்டபோது இது சந்தையை விட மலிவானது. ஒரு பாட்டில் 2-3 மாதங்கள் வரும்.",
                AppLanguage.BENGALI to "প্রথম দেখায় আমারও তাই মনে হয়েছিল! কিন্তু প্রতিদিনের ব্যবহারের খরচ হিসাব করে দেখলাম এটি বাজারের চেয়েও সাশ্রয়ী। একটি বোতল ২-৩ মাস চলে এবং স্বাস্থ্যের কোনো ক্ষতি করে না।"
            )
        ),
        ObjectionItem(
            id = "obj_3",
            title = "I don't have time for this business",
            category = "Time Commitment",
            keyPrinciple = "1-Hour Daily Blueprint • Part-time Leveraged Income",
            englishScript = "I totally get it! Most of our top earners are working professionals and homemakers who started with just 45 minutes a day during their commute or evenings. You don't leave what you're doing; you simply redirect daily habits and let our automated platform do the heavy lifting.",
            hindiScript = "बिल्कुल सही कहा! हमारे सबसे सफल लीडर्स भी फुल-टाइम जॉब या घर के काम के साथ ही शुरू किए थे। इसमें दिनभर नहीं लगना, बस रोज शाम को 45 मिनट सोशल मीडिया पर काम करके अपनी पार्ट-टाइम इनकम शुरू की जा सकती है।",
            localizedTitles = mapOf(
                AppLanguage.HINDI to "मेरे पास इस बिज़नेस के लिए समय नहीं है",
                AppLanguage.MARATHI to "माझ्याकडे या व्यवसायासाठी वेळ नाही",
                AppLanguage.GUJARATI to "મારી પાસે આ બિઝનેસ માટે સમય નથી",
                AppLanguage.KANNADA to "ಈ ವ್ಯವಹಾರಕ್ಕೆ ನನ್ನ ಬಳಿ ಸಮಯವಿಲ್ಲ",
                AppLanguage.TELUGU to "ఈ వ్యాపారానికి నాకు సమయం లేదు",
                AppLanguage.TAMIL to "இந்த வணிகத்திற்கு என்னிடம் நேரம் இல்லை",
                AppLanguage.BENGALI to "এই ব্যবসার জন্য আমার সময় নেই"
            ),
            localizedPrinciples = mapOf(
                AppLanguage.HINDI to "रोजाना 45 मिनट • पार्ट-टाइम आय",
                AppLanguage.MARATHI to "दररोज ४५ मिनिटे • पार्ट-टाइम उत्पन्न",
                AppLanguage.GUJARATI to "દરરોજ ૪૫ મિનિટ • પાર્ટ-ટાઇમ આવક",
                AppLanguage.KANNADA to "ದಿನಕ್ಕೆ 45 ನಿಮಿಷ • ಪಾರ್ಟ್-ಟೈಮ್ ಆದಾಯ",
                AppLanguage.TELUGU to "రోజుకు 45 నిమిషాలు • పార్ట్-టైమ్ ఆదాయం",
                AppLanguage.TAMIL to "தினமும் 45 நிமிடம் • பகுதி நேர வருமானம்",
                AppLanguage.BENGALI to "প্রতিদিন ৪৫ মিনিট • পার্ট-টাইম আয়"
            ),
            localizedScripts = mapOf(
                AppLanguage.MARATHI to "बरोबर आहे! आमचे बहुतेक यशस्वी लीडर्स नोकरी किंवा घरकाम सांभाळूनच दिवसातून फक्त ४५ मिनिटे देऊन पुढे गेले आहेत. तुमचे सध्याचे काम न सोडता मोबाईलवरून पार्ट-टाइम उत्पन्न सुरू करता येते.",
                AppLanguage.GUJARATI to "બિલકુલ સાચી વાત! અમારા મોટાભાગના સફળ લીડર્સે નોકરી કે ઘરકામ સાથે રોજ માત્ર ૪૫ મિનિટ આપીને શરૂઆત કરી હતી. તમારું ચાલુ કામ છોડ્યા વિના પાર્ટ-ટાઇમ આવક ઊભી કરી શકાય છે.",
                AppLanguage.KANNADA to "ನಿಜ! ನಮ್ಮ ಅನೇಕ ಯಶಸ್ವಿ ನಾಯಕರು ಕೆಲಸ ಅಥವಾ ಮನೆಕೆಲಸದ ಜೊತೆಗೆ ದಿನಕ್ಕೆ ಕೇವಲ 45 ನಿಮಿಷ ನೀಡಿ ಪ್ರಾರಂಭಿಸಿದರು. ನಿಮ್ಮ ಈಗಿನ ಕೆಲಸ ಬಿಡದೆಯೇ ಪಾರ್ಟ್-ಟೈಮ್ ಆದಾಯ ಗಳಿಸಬಹುದು.",
                AppLanguage.TELUGU to "నిజమే! మా అగ్రశ్రేణి లీడర్లు కూడా ఉద్యోగం లేదా ఇంటి పనులతో పాటు రోజుకు కేవలం 45 నిమిషాలు కేటాయించి ప్రారంభించారు. మీ ప్రస్తుత పనిని వదలకుండానే పార్ట్-టైమ్ ఆదాయం పొందవచ్చు.",
                AppLanguage.TAMIL to "உண்மைதான்! எங்கள் முன்னணித் தலைவர்கள் பலரும் வேலை அல்லது குடும்பப் பொறுப்புகளுடன் தினமும் 45 நிமிடங்கள் மட்டுமே செலவழித்துத் தொடங்கினர். பகுதி நேர வருமானமாக எளிதில் செய்யலாம்.",
                AppLanguage.BENGALI to "একদম ঠিক! আমাদের সফল লিডারদের অনেকেই চাকরি বা সংসারের কাজের পাশাপাশি দিনে মাত্র ৪৫ মিনিট সময় দিয়ে শুরু করেছেন। বর্তমান কাজ না ছেড়েই মোবাইল থেকে পার্ট-টাইম আয় শুরু করা যায়।"
            )
        ),
        ObjectionItem(
            id = "obj_4",
            title = "I am not good at convincing people or selling",
            category = "Skills & Confidence",
            keyPrinciple = "Sharing vs Selling • Recommendation System",
            englishScript = "You don't need to convince anyone! Think about it—when you love a movie or a good restaurant, do you convince your friends or just share your genuine experience? That's all we do: share real product benefits and send them a link to explore.",
            hindiScript = "आपको किसी को कन्विंस करने की जरूरत ही नहीं है! जैसे हम कोई अच्छी फिल्म या रेस्टोरेंट पसंद आने पर दोस्तों को बताते हैं, वैसे ही यहाँ सिर्फ अपने प्रोडक्ट्स का सही अनुभव शेयर करना होता है। बाकी सारी ट्रेनिंग हमारी टीम देती है।",
            localizedTitles = mapOf(
                AppLanguage.HINDI to "मैं लोगों को मनाने या बेचने में अच्छा नहीं हूँ",
                AppLanguage.MARATHI to "मला लोकांना समजावणे किंवा विक्री करणे जमत नाही",
                AppLanguage.GUJARATI to "મને લોકોને સમજાવતા કે વેચાણ કરતા આવડતું નથી",
                AppLanguage.KANNADA to "ಜನರನ್ನು ಒಪ್ಪಿಸಲು ಅಥವಾ ಮಾರಾಟ ಮಾಡಲು ನನಗೆ ಬರುವುದಿಲ್ಲ",
                AppLanguage.TELUGU to "నేను వ్యక్తులను ఒప్పించడం లేదా అమ్మడంలో మంచివాడిని కాదు",
                AppLanguage.TAMIL to "மக்களை சம்மதிக்க வைக்கவோ விற்கவோ எனக்குத் தெரியாது",
                AppLanguage.BENGALI to "আমি মানুষকে বোঝাতে বা বিক্রি করতে পারি না"
            ),
            localizedPrinciples = mapOf(
                AppLanguage.HINDI to "शेयरिंग बनाम सेलिंग • अनुभव साझा करना",
                AppLanguage.MARATHI to "शेअरिंग विरुद्ध विक्री • अनुभव सांगणे",
                AppLanguage.GUJARATI to "શેરિંગ વિરુદ્ધ સેલિંગ • અનુભવ વહેંચવો",
                AppLanguage.KANNADA to "ಹಂಚಿಕೆ vs ಮಾರಾಟ • ಅನುಭವ ಹಂಚಿಕೆ",
                AppLanguage.TELUGU to "షేరింగ్ vs సెల్లింగ్ • నిజమైన అనుభవం",
                AppLanguage.TAMIL to "பகிர்வு vs விற்பனை • அனுபவப் பகிர்வு",
                AppLanguage.BENGALI to "শেয়ারিং বনাম সেলিং • অভিজ্ঞতা ভাগ করা"
            ),
            localizedScripts = mapOf(
                AppLanguage.MARATHI to "तुम्हाला कोणालाही कन्विन्स करण्याची गरज नाही! जसे आपण एखादा चांगला चित्रपट किंवा हॉटेल आवडल्यास मित्रांना सांगतो, तसेच येथे उत्पादनांचा अनुभव शेअर करायचा असतो. बाकी सर्व ट्रेनिंग आमची टीम देते.",
                AppLanguage.GUJARATI to "તમારે કોઈને મનાવવાની જરૂર જ નથી! જેમ આપણે કોઈ સારી ફિલ્મ કે રેસ્ટોરન્ટ ગમે ત્યારે મિત્રોને કહીએ છીએ, તેમ અહીં ફક્ત પ્રોડક્ટનો સાચો અનુભવ શેર કરવાનો છે.",
                AppLanguage.KANNADA to "ನೀವು ಯಾರನ್ನೂ ಒತ್ತಾಯಿಸುವ ಅಗತ್ಯವಿಲ್ಲ! ಒಳ್ಳೆಯ ಸಿನಿಮಾ ಅಥವಾ ಹೋಟೆಲ್ ಇಷ್ಟವಾದಾಗ ಸ್ನೇಹಿತರಿಗೆ ಹೇಗೆ ಹೇಳುತ್ತೇವೋ, ಹಾಗೆಯೇ ಇಲ್ಲಿ ಉತ್ಪನ್ನಗಳ ಅನುಭವ ಹಂಚಿಕೊಂಡರೆ ಸಾಕು.",
                AppLanguage.TELUGU to "మీరు ఎవరినీ బలవంతంగా ఒప్పించాల్సిన అవసరం లేదు! మనకు నచ్చిన సినిమా లేదా హోటల్ గురించి స్నేహితులకు ఎలా చెప్తామో, ఇక్కడ కూడా ఉత్పత్తి అనుభవాన్ని షేర్ చేయడమే.",
                AppLanguage.TAMIL to "நீங்கள் யாரையும் கட்டாயப்படுத்தத் தேவையில்லை! நமக்குப் பிடித்த திரைப்படம் அல்லது உணவகத்தை நண்பர்களிடம் பகிர்வது போல, பொருட்களின் நல்ல அனுபவத்தைப் பகிர்ந்தால் போதும்.",
                AppLanguage.BENGALI to "আপনাকে কাউকে কনভিন্স করতে হবে না! ভালো সিনেমা বা রেস্তোরাঁ পছন্দ হলে যেমন বন্ধুদের বলি, এখানেও পণ্যের আসল অভিজ্ঞতা শেয়ার করাই কাজ। বাকি প্রশিক্ষণ আমাদের টিম দেয়।"
            )
        ),
        ObjectionItem(
            id = "obj_5",
            title = "I tried direct selling before and failed",
            category = "Past Failure",
            keyPrinciple = "System Duplication • Digital Support & Mentorship",
            englishScript = "I respect your honesty. The truth is, people fail when they join without an organized system or good mentors. That's why we use this modern digital platform—you have daily step-by-step guidance so you never get stuck alone.",
            hindiScript = "आपकी बात बिल्कुल सही है। पहले लोग इसलिए फेल होते थे क्योंकि उनके पास कोई डिजिटल सिस्टम और सही मेंटॉरशिप नहीं थी। आज हमारी टीम में फोन से ही सब कुछ ऑटोमेटेड है, जिससे हर नए व्यक्ति को 100% सपोर्ट मिलता है।",
            localizedTitles = mapOf(
                AppLanguage.HINDI to "मैंने पहले डायरेक्ट सेलिंग की थी पर सफल नहीं हुआ",
                AppLanguage.MARATHI to "मी आधी डायरेक्ट सेलिंग केले होते पण अपयशी झालो",
                AppLanguage.GUJARATI to "મેં પહેલાં ડાયરેક્ટ સેલિંગ કર્યું હતું પણ સફળ ન થયો",
                AppLanguage.KANNADA to "ನಾನು ಮೊದಲು ಡೈರೆಕ್ಟ್ ಸೆಲ್ಲಿಂಗ್ ಪ್ರಯತ್ನಿಸಿ ವಿಫಲವಾಗಿದ್ದೇನೆ",
                AppLanguage.TELUGU to "నేను గతంలో డైరెక్ట్ సెల్లింగ్ ప్రయత్నించి విఫలమయ్యాను",
                AppLanguage.TAMIL to "நான் முன்பு நேரடி விற்பனையில் முயற்சித்து தோல்வியடைந்தேன்",
                AppLanguage.BENGALI to "আমি আগে ডাইরেক্ট সেলিং করে সফল হইনি"
            ),
            localizedPrinciples = mapOf(
                AppLanguage.HINDI to "सिस्टम और मेंटॉरशिप • डिजिटल प्लेटफॉर्म",
                AppLanguage.MARATHI to "सिस्टीम आणि मार्गदर्शन • डिजिटल प्लॅटफॉर्म",
                AppLanguage.GUJARATI to "સિસ્ટમ અને માર્ગદર્શન • ડિજિટલ પ્લેટફોર્મ",
                AppLanguage.KANNADA to "ವ್ಯವಸ್ಥಿತ ಮಾರ್ಗದರ್ಶನ • ಡಿಜಿಟಲ್ ವೇದಿಕೆ",
                AppLanguage.TELUGU to "సిస్టమ్ & మెంటర్‌షిప్ • డిజిటల్ ప్లాట్‌ఫారమ్",
                AppLanguage.TAMIL to "சரியான வழிகாட்டுதல் • டிஜிட்டல் தளம்",
                AppLanguage.BENGALI to "সিস্টেম ও মেন্টরশিপ • ডিজিটাল প্ল্যাটফর্ম"
            ),
            localizedScripts = mapOf(
                AppLanguage.MARATHI to "तुमचे म्हणणे अगदी खरे आहे. पूर्वी योग्य सिस्टीम आणि मार्गदर्शक नसल्यामुळे लोक मागे राहायचे. आज आमच्या डिजिटल अॅप आणि टीम सपोर्टमुळे प्रत्येक नवीन व्यक्तीला स्टेप-बाय-स्टेप मदत मिळते.",
                AppLanguage.GUJARATI to "તમારી વાત બિલકુલ સાચી છે. પહેલાં યોગ્ય ડિજિટલ સિસ્ટમ અને મેન્ટરશિપ ન હોવાથી લોકો નિષ્ફળ જતા. આજે આ પ્લેટફોર્મ પર તમને દરરોજ સ્ટેપ-બાય-સ્ટેપ પૂરો સપોર્ટ મળે છે.",
                AppLanguage.KANNADA to "ನಿಮ್ಮ ಅನುಭವ ನಿಜವಾಗಿದೆ. ಸರಿಯಾದ ವ್ಯವಸ್ಥೆ ಮತ್ತು ಮಾರ್ಗದರ್ಶಕರು ಇಲ್ಲದಿದ್ದಾಗ ಜನರು ವಿಫಲರಾಗುತ್ತಾರೆ. ಆದರೆ ಇಲ್ಲಿ ನಮ್ಮ ಡಿಜಿಟಲ್ ಪ್ಲಾಟ್‌ಫಾರ್ಮ್‌ನಲ್ಲಿ ಪ್ರತಿದಿನ ಹಂತ-ಹಂತದ ಮಾರ್ಗದರ್ಶನ ಸಿಗುತ್ತದೆ.",
                AppLanguage.TELUGU to "మీరు నిజం చెప్పారు. సరైన డిజిటల్ సిస్టమ్ మరియు మెంటార్లు లేనప్పుడు చాలా మంది విఫలమవుతారు. కానీ ఈ ఆధునిక యాప్‌లో మీకు ప్రతిరోజూ స్టెప్-బై-స్టెప్ గైడెన్స్ మరియు పూర్తి సపోర్ట్ ఉంటుంది.",
                AppLanguage.TAMIL to "உங்கள் அனுபவம் உண்மையானது. சரியான வழிகாட்டுதல் மற்றும் டிஜிட்டல் அமைப்பு இல்லாததால் முன்பு தோல்வி ஏற்பட்டது. ஆனால் இப்போது இந்தத் தளத்தில் தினசரி வழிகாட்டுதல் கிடைக்கிறது.",
                AppLanguage.BENGALI to "আপনার কথা একদম ঠিক। আগে সঠিক ডিজিটাল সিস্টেম ও মেন্টরশিপ না থাকায় অনেকেই ব্যর্থ হতেন। এখন আমাদের এই আধুনিক প্ল্যাটফর্মে প্রতিদিন ধাপে ধাপে সম্পূর্ণ সাপোর্ট পাওয়া যায়।"
            )
        )
    )
}
