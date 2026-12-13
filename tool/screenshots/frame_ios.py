"""App Store screenshots: frames the raw phone captures at iPhone 6.9" size (1320 x 2868).

Captions are rendered by a headless Chromium browser (Edge or Chrome) so every
Indian script shapes correctly. The palm caption differs from Google Play: line
detection runs only on Android, and App Store screenshots must show only what
the iPhone app does.

usage: python frame_ios.py RAWDIR OUTDIR [lang ...]     (default: all 8 languages)
RAWDIR holds <lang>-<screen>.png (1080 x 2400 phone captures) and optional
<lang>-<screen>.crop files with the bottom crop line.
"""
import base64
import io
import os
import shutil
import subprocess
import sys

from PIL import Image

W, H = 1320, 2868
RAW, OUT = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
LANGS = sys.argv[3:] or ['en', 'hi', 'mr', 'bn', 'ta', 'te', 'kn', 'ml']
TMP = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'html')
os.makedirs(TMP, exist_ok=True)


def browser():
    for p in [
        r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
        r'C:\Program Files\Google\Chrome\Application\chrome.exe',
        '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
        '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',
    ]:
        if os.path.exists(p):
            return p
    for name in ['google-chrome', 'chromium', 'msedge']:
        if shutil.which(name):
            return shutil.which(name)
    sys.exit('Needs Microsoft Edge or Google Chrome to render captions.')


BROWSER = browser()

# screen -> (top, bottom, title colour, subtitle colour)
STYLE = {
    'today': ('#0B0E22', '#232A5C', '#F0C674', '#D9DCF0'),
    'kundli': ('#FFF3E0', '#F6D2A8', '#B3470A', '#5A3A22'),
    'dasha': ('#FFF3E0', '#F3C9A0', '#B3470A', '#5A3A22'),
    'panchang': ('#F7F7F4', '#DCE1E6', '#1F2937', '#4B5563'),
    'match': ('#FFF1F4', '#F6C6D5', '#A3285E', '#5B2440'),
    'palm': ('#000000', '#221A3D', '#C9B8FF', '#D8D2EE'),
    'calendar': ('#000000', '#14213A', '#9FE3D3', '#D5E4EE'),
    'ask': ('#0B0E22', '#2A2360', '#F0C674', '#D9DCF0'),
}
ORDER = ['today', 'kundli', 'dasha', 'panchang', 'match', 'palm', 'calendar', 'ask']

T = {
    'en': [
        ('Your day, read from your own chart', 'Daily horoscope with advice for your job, business, studies and family life'),
        ('Your Kundli in seconds', 'North and South Indian charts with planets, yogas and doshas'),
        ('What your Dasha means for you', 'Your running period explained simply, with what to be careful about'),
        ('Daily Panchang for your city', 'Tithi, nakshatra, yoga, karana, sunrise and good times'),
        ('Kundli matching, explained honestly', 'Ashtakoot Guna Milan with clear advice and what you can do'),
        ('Palm reading guide', 'Step by step: hand shape, lines and mounts. Your photo never leaves your phone'),
        ('Hindu calendar', 'Every tithi, festival, Ekadashi and vrat of the month'),
        ('Ask about your chart', 'Career, studies, relationships - answered offline, on your phone'),
    ],
    'hi': [
        ('आपकी अपनी कुंडली से आज का दिन', 'नौकरी, व्यापार, पढ़ाई और परिवार के लिए सलाह के साथ दैनिक राशिफल'),
        ('सेकंडों में आपकी कुंडली', 'उत्तर और दक्षिण भारतीय चार्ट, ग्रह, योग और दोष'),
        ('आपकी दशा का आपके लिए अर्थ', 'चल रही दशा सरल शब्दों में, और किन बातों का ध्यान रखें'),
        ('आपके शहर का दैनिक पंचांग', 'तिथि, नक्षत्र, योग, करण, सूर्योदय और शुभ समय'),
        ('कुंडली मिलान, ईमानदारी से समझाया', 'अष्टकूट गुण मिलान, स्पष्ट सलाह के साथ'),
        ('हस्तरेखा मार्गदर्शिका', 'कदम-दर-कदम: हाथ का आकार, रेखाएँ और पर्वत। आपकी फ़ोटो फ़ोन से बाहर नहीं जाती'),
        ('हिंदू कैलेंडर', 'महीने की हर तिथि, त्योहार, एकादशी और व्रत'),
        ('अपनी कुंडली के बारे में पूछें', 'करियर, पढ़ाई, रिश्ते – ऑफ़लाइन, आपके फ़ोन पर ही जवाब'),
    ],
    'mr': [
        ('तुमच्या स्वतःच्या कुंडलीवरून आजचा दिवस', 'नोकरी, व्यवसाय, अभ्यास आणि कुटुंबासाठी सल्ल्यासह दैनिक राशीभविष्य'),
        ('काही सेकंदांत तुमची कुंडली', 'उत्तर व दक्षिण भारतीय चार्ट, ग्रह, योग आणि दोष'),
        ('तुमच्या दशेचा तुमच्यासाठी अर्थ', 'चालू दशा सोप्या शब्दांत, आणि कशाची काळजी घ्यावी'),
        ('तुमच्या शहराचे दैनिक पंचांग', 'तिथी, नक्षत्र, योग, करण, सूर्योदय आणि शुभ वेळा'),
        ('कुंडली जुळणी, प्रामाणिकपणे समजावलेली', 'अष्टकूट गुणमिलन, स्पष्ट सल्ल्यासह'),
        ('हस्तरेषा मार्गदर्शक', 'टप्प्याटप्प्याने: हाताचा आकार, रेषा आणि पर्वत. तुमचा फोटो फोनबाहेर जात नाही'),
        ('हिंदू दिनदर्शिका', 'महिन्यातील प्रत्येक तिथी, सण, एकादशी आणि व्रत'),
        ('तुमच्या कुंडलीबद्दल विचारा', 'करिअर, अभ्यास, नाती – ऑफलाइन, तुमच्या फोनवरच उत्तरे'),
    ],
    'bn': [
        ('আপনার নিজের ছক থেকে আজকের দিন', 'চাকরি, ব্যবসা, পড়াশোনা ও পরিবারের পরামর্শসহ দৈনিক রাশিফল'),
        ('কয়েক সেকেন্ডে আপনার কুণ্ডলী', 'উত্তর ও দক্ষিণ ভারতীয় ছক, গ্রহ, যোগ ও দোষ'),
        ('আপনার দশার অর্থ আপনার জন্য', 'চলতি দশা সহজ ভাষায়, আর কোন বিষয়ে সাবধান থাকবেন'),
        ('আপনার শহরের দৈনিক পঞ্জিকা', 'তিথি, নক্ষত্র, যোগ, করণ, সূর্যোদয় ও শুভ সময়'),
        ('কুণ্ডলী মিলন, সততার সঙ্গে ব্যাখ্যা', 'অষ্টকূট গুণ মিলন, স্পষ্ট পরামর্শসহ'),
        ('হস্তরেখা নির্দেশিকা', 'ধাপে ধাপে: হাতের আকার, রেখা ও পর্বত। আপনার ছবি ফোনের বাইরে যায় না'),
        ('হিন্দু ক্যালেন্ডার', 'মাসের প্রতিটি তিথি, উৎসব, একাদশী ও ব্রত'),
        ('আপনার ছক নিয়ে জিজ্ঞাসা করুন', 'কেরিয়ার, পড়াশোনা, সম্পর্ক – অফলাইনে, আপনার ফোনেই উত্তর'),
    ],
    'ta': [
        ('உங்கள் ஜாதகத்திலிருந்து இன்றைய நாள்', 'வேலை, தொழில், படிப்பு, குடும்பத்துக்கான ஆலோசனையுடன் தினசரி ராசிபலன்'),
        ('சில நொடிகளில் உங்கள் ஜாதகம்', 'வட மற்றும் தென்னிந்திய கட்டங்கள், கிரகங்கள், யோகங்கள், தோஷங்கள்'),
        ('உங்கள் தசை உங்களுக்குச் சொல்வது', 'நடப்பு தசை எளிய மொழியில், எதில் கவனம் தேவை என்பதுடன்'),
        ('உங்கள் நகரத்துக்கான தினசரி பஞ்சாங்கம்', 'திதி, நட்சத்திரம், யோகம், கரணம், சூரிய உதயம், நல்ல நேரம்'),
        ('திருமணப் பொருத்தம், நேர்மையான விளக்கம்', 'பத்துப் பொருத்தம், தெளிவான ஆலோசனையுடன்'),
        ('கைரேகை வழிகாட்டி', 'படிப்படியாக: கையின் வடிவம், ரேகைகள், மேடுகள். உங்கள் புகைப்படம் போனை விட்டு வெளியே போகாது'),
        ('இந்து நாட்காட்டி', 'மாதத்தின் ஒவ்வொரு திதி, பண்டிகை, ஏகாதசி, விரதம்'),
        ('உங்கள் ஜாதகம் பற்றிக் கேளுங்கள்', 'வேலை, படிப்பு, உறவுகள் – ஆஃப்லைனில், உங்கள் போனிலேயே பதில்'),
    ],
    'te': [
        ('మీ సొంత జాతకం నుండి ఈ రోజు', 'ఉద్యోగం, వ్యాపారం, చదువు, కుటుంబానికి సలహాలతో రోజువారీ రాశిఫలం'),
        ('క్షణాల్లో మీ జాతకం', 'ఉత్తర, దక్షిణ భారత చార్టులు, గ్రహాలు, యోగాలు, దోషాలు'),
        ('మీ దశ మీకు ఏమి చెబుతుంది', 'నడుస్తున్న దశ సరళమైన మాటల్లో, దేనిపై జాగ్రత్తగా ఉండాలో'),
        ('మీ నగరానికి రోజువారీ పంచాంగం', 'తిథి, నక్షత్రం, యోగం, కరణం, సూర్యోదయం, మంచి సమయాలు'),
        ('జాతక పొంతన, నిజాయితీగా వివరణ', 'పది పొంతనలు, స్పష్టమైన సలహాతో'),
        ('హస్తరేఖ మార్గదర్శి', 'అడుగడుగునా: చేతి ఆకారం, రేఖలు, పర్వతాలు. మీ ఫోటో ఫోన్ దాటి వెళ్లదు'),
        ('హిందూ క్యాలెండర్', 'నెలలోని ప్రతి తిథి, పండుగ, ఏకాదశి, వ్రతం'),
        ('మీ జాతకం గురించి అడగండి', 'కెరీర్, చదువు, సంబంధాలు – ఆఫ్‌లైన్‌లో, మీ ఫోన్‌లోనే జవాబులు'),
    ],
    'kn': [
        ('ನಿಮ್ಮ ಸ್ವಂತ ಜಾತಕದಿಂದ ಇಂದಿನ ದಿನ', 'ಉದ್ಯೋಗ, ವ್ಯಾಪಾರ, ಓದು ಮತ್ತು ಕುಟುಂಬಕ್ಕೆ ಸಲಹೆಯೊಂದಿಗೆ ದಿನ ಭವಿಷ್ಯ'),
        ('ಕ್ಷಣಗಳಲ್ಲಿ ನಿಮ್ಮ ಜಾತಕ', 'ಉತ್ತರ ಮತ್ತು ದಕ್ಷಿಣ ಭಾರತೀಯ ಕುಂಡಲಿ, ಗ್ರಹಗಳು, ಯೋಗಗಳು, ದೋಷಗಳು'),
        ('ನಿಮ್ಮ ದಶೆಯ ಅರ್ಥ ನಿಮಗೆ', 'ನಡೆಯುತ್ತಿರುವ ದಶೆ ಸರಳವಾಗಿ, ಯಾವುದರ ಬಗ್ಗೆ ಎಚ್ಚರ ಎಂಬುದರೊಂದಿಗೆ'),
        ('ನಿಮ್ಮ ನಗರದ ದೈನಿಕ ಪಂಚಾಂಗ', 'ತಿಥಿ, ನಕ್ಷತ್ರ, ಯೋಗ, ಕರಣ, ಸೂರ್ಯೋದಯ ಮತ್ತು ಶುಭ ಸಮಯ'),
        ('ಜಾತಕ ಹೊಂದಾಣಿಕೆ, ಪ್ರಾಮಾಣಿಕ ವಿವರಣೆ', 'ಹತ್ತು ಪೊರುತ್ತಂ, ಸ್ಪಷ್ಟ ಸಲಹೆಯೊಂದಿಗೆ'),
        ('ಹಸ್ತರೇಖೆ ಮಾರ್ಗದರ್ಶಿ', 'ಹಂತ ಹಂತವಾಗಿ: ಕೈಯ ಆಕಾರ, ರೇಖೆಗಳು ಮತ್ತು ಪರ್ವತಗಳು. ನಿಮ್ಮ ಫೋಟೋ ಫೋನ್‌ನಿಂದ ಹೊರಹೋಗುವುದಿಲ್ಲ'),
        ('ಹಿಂದೂ ಕ್ಯಾಲೆಂಡರ್', 'ತಿಂಗಳ ಪ್ರತಿ ತಿಥಿ, ಹಬ್ಬ, ಏಕಾದಶಿ ಮತ್ತು ವ್ರತ'),
        ('ನಿಮ್ಮ ಜಾತಕದ ಬಗ್ಗೆ ಕೇಳಿ', 'ವೃತ್ತಿ, ಓದು, ಸಂಬಂಧಗಳು – ಆಫ್‌ಲೈನ್‌ನಲ್ಲಿ, ನಿಮ್ಮ ಫೋನ್‌ನಲ್ಲೇ ಉತ್ತರ'),
    ],
    'ml': [
        ('നിങ്ങളുടെ ജാതകത്തിൽ നിന്ന് ഇന്നത്തെ ദിവസം', 'ജോലി, ബിസിനസ്, പഠനം, കുടുംബം എന്നിവയ്ക്കുള്ള ഉപദേശത്തോടെ ദിനഫലം'),
        ('നിമിഷങ്ങൾക്കുള്ളിൽ നിങ്ങളുടെ ജാതകം', 'ഉത്തര, ദക്ഷിണേന്ത്യൻ ചാർട്ടുകൾ, ഗ്രഹങ്ങൾ, യോഗങ്ങൾ, ദോഷങ്ങൾ'),
        ('നിങ്ങളുടെ ദശയുടെ അർത്ഥം', 'നടക്കുന്ന ദശ ലളിതമായി, എന്തിൽ ശ്രദ്ധിക്കണം എന്നതും'),
        ('നിങ്ങളുടെ നഗരത്തിന്റെ ദൈനംദിന പഞ്ചാംഗം', 'തിഥി, നക്ഷത്രം, യോഗം, കരണം, സൂര്യോദയം, നല്ല സമയം'),
        ('ജാതകപ്പൊരുത്തം, സത്യസന്ധമായ വിശദീകരണം', 'പത്ത് പൊരുത്തങ്ങൾ, വ്യക്തമായ ഉപദേശത്തോടെ'),
        ('ഹസ്തരേഖാ വഴികാട്ടി', 'ഘട്ടം ഘട്ടമായി: കൈയുടെ ആകൃതി, രേഖകൾ, പർവതങ്ങൾ. നിങ്ങളുടെ ഫോട്ടോ ഫോണിന് പുറത്തുപോകില്ല'),
        ('ഹിന്ദു കലണ്ടർ', 'മാസത്തിലെ ഓരോ തിഥിയും ഉത്സവവും ഏകാദശിയും വ്രതവും'),
        ('നിങ്ങളുടെ ജാതകത്തെക്കുറിച്ച് ചോദിക്കൂ', 'ജോലി, പഠനം, ബന്ധങ്ങൾ – ഓഫ്‌ലൈനായി, നിങ്ങളുടെ ഫോണിൽ തന്നെ ഉത്തരം'),
    ],
}

PAGE = """<!doctype html><html><head><meta charset="utf-8"><style>
html,body{{margin:0;width:{W}px;height:{H}px;overflow:hidden}}
body{{background:linear-gradient({top},{bottom});font-family:'Nirmala UI','Noto Sans','Kohinoor Devanagari',sans-serif;text-align:center}}
h1{{margin:150px 80px 0;font-size:{tsize}px;line-height:1.22;font-weight:700;color:{tcol}}}
p{{margin:34px 100px 0;font-size:48px;line-height:1.4;color:{scol}}}
.wrap{{position:absolute;left:0;right:0;top:0;display:flex;justify-content:center}}
.phone{{background:#16161a;border-radius:96px;padding:22px;box-shadow:0 36px 72px rgba(0,0,0,.45)}}
.phone img{{display:block;width:{pw}px;border-radius:76px}}
</style></head><body><h1>{title}</h1><p>{sub}</p>
<div class="wrap" id="w"><div class="phone"><img src="data:image/png;base64,{img}"></div></div>
<script>
// Phone below the text; centred in the space left when it is short.
const text = document.querySelector('p').getBoundingClientRect().bottom + 70;
const ph = document.querySelector('.phone').getBoundingClientRect().height;
const w = document.getElementById('w');
w.style.top = (ph < {H} - text ? text + ({H} - text - ph) / 2 - 30 : text) + 'px';
</script></body></html>"""

for lang in LANGS:
    for i, screen in enumerate(ORDER):
        src = os.path.join(RAW, f'{lang}-{screen}.png')
        if not os.path.exists(src):
            print('missing', src)
            continue
        crop_file = os.path.join(RAW, f'{lang}-{screen}.crop')
        full = Image.open(src).convert('RGB')
        # Drop Android's status bar (top 110 px) and gesture bar.
        if os.path.exists(crop_file):
            # Cut the content short, then put the bottom navigation bar back under it.
            cut = int(open(crop_file).read())
            top_part = full.crop((0, 110, 1080, cut))
            nav = full.crop((0, 2118, 1080, 2330))
            im = Image.new('RGB', (1080, top_part.height + nav.height))
            im.paste(top_part, (0, 0))
            im.paste(nav, (0, top_part.height))
        else:
            im = full.crop((0, 110, 1080, 2330))
        buf = io.BytesIO()
        im.save(buf, 'PNG')
        title, sub = T[lang][i]
        top, bottom_col, tcol, scol = STYLE[screen]
        tsize = 104 if len(title) <= 24 else (90 if len(title) <= 32 else 78)
        html = PAGE.format(W=W, H=H, top=top, bottom=bottom_col, tcol=tcol, scol=scol, title=title, sub=sub,
                           tsize=tsize, pw=1000, img=base64.b64encode(buf.getvalue()).decode())
        page = os.path.join(TMP, f'ios-{lang}-{screen}.html')
        with open(page, 'w', encoding='utf-8') as f:
            f.write(html)
        out_dir = os.path.join(OUT, lang)
        os.makedirs(out_dir, exist_ok=True)
        out = os.path.join(out_dir, f'{i + 1}-{screen}.png')
        subprocess.run([BROWSER, '--headless=new', '--disable-gpu', '--hide-scrollbars',
                        '--force-device-scale-factor=1', f'--screenshot={out}', f'--window-size={W},{H}',
                        'file:///' + page.replace('\\', '/').lstrip('/')],
                       capture_output=True, timeout=90)
        # The App Store refuses images with an alpha channel.
        Image.open(out).convert('RGB').save(out, optimize=True)
        print(lang, screen, Image.open(out).size)
