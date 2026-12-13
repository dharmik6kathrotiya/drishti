import 'learn_content.dart';

/// English glossary and lessons. Every other language follows these ids.
const learnEn = LearnTexts(
  glossary: {
    'lagna': GlossaryText(
      "Lagna (ascendant)",
      "The sign and degree rising on the eastern horizon at the moment of birth. It changes about one degree every "
          "four minutes, so it needs an exact birth time. The first house is counted from it.",
    ),
    'rashi': GlossaryText(
      "Rashi (sign)",
      "One of the twelve equal 30-degree parts of the zodiac, such as Mesha or Simha. In India, \"your rashi\" "
          "usually means the sign the Moon was in at birth.",
    ),
    'nakshatra': GlossaryText(
      "Nakshatra (lunar mansion)",
      "One of 27 equal parts of the zodiac, each 13°20′ wide and named after a star or star group near it. The Moon "
          "passes through about one nakshatra a day.",
    ),
    'pada': GlossaryText(
      "Pada (quarter)",
      "A quarter of a nakshatra, 3°20′ wide, giving 108 padas in all. The Moon's pada at birth gives the "
          "traditional first syllable for a name.",
    ),
    'graha': GlossaryText(
      "Graha",
      "One of the nine bodies or points used in Vedic astrology: Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn, "
          "Rahu and Ketu. The word means \"that which seizes\", not \"planet\".",
    ),
    'bhava': GlossaryText(
      "Bhava (house)",
      "One of the twelve divisions of the chart counted from the lagna. Tradition links each house with areas of "
          "life, such as the 7th with marriage and the 10th with work.",
    ),
    'kundli': GlossaryText(
      "Kundli (birth chart)",
      "A map of where the Sun, Moon and planets stood in the zodiac at one moment, seen from one place. It is drawn "
          "in North, South or East Indian style, or as a Western wheel.",
    ),
    'tithi': GlossaryText(
      "Tithi (lunar day)",
      "The time the Moon takes to gain 12 degrees on the Sun. There are 30 tithis in a lunar month, and each lasts "
          "about 20 to 27 hours.",
    ),
    'paksha': GlossaryText(
      "Paksha (lunar fortnight)",
      "Half of a lunar month. Shukla paksha, the bright half, runs from new moon to full moon; Krishna paksha, the "
          "dark half, runs from full moon to new moon.",
    ),
    'vara': GlossaryText(
      "Vara (weekday)",
      "The day of the week, one of the five limbs of the panchang. Each weekday is named after a graha, from "
          "Ravivara (Sunday, the Sun) to Shanivara (Saturday, Saturn).",
    ),
    'yoga_panchang': GlossaryText(
      "Yoga (panchang)",
      "One of the five limbs of the panchang: the sum of the Sun's and Moon's longitudes divided into 27 equal "
          "parts, such as Vishkambha or Siddhi. It is a calculation, not a chart combination.",
    ),
    'yoga_chart': GlossaryText(
      "Yoga (chart combination)",
      "A combination of placements in a birth chart that the classical texts describe with a result, such as "
          "Gajakesari or Raja yoga. Different from the panchang yoga and from the practice of yoga.",
    ),
    'karana': GlossaryText(
      "Karana",
      "Half of a tithi, the time the Moon takes to gain 6 degrees on the Sun. There are 11 karanas, which repeat "
          "through the month; one of the five limbs of the panchang.",
    ),
    'panchang': GlossaryText(
      "Panchang",
      "The Hindu almanac. Its \"five limbs\" are vara, tithi, nakshatra, yoga and karana, usually given with sunrise, "
          "sunset and the lunar month for one place.",
    ),
    'dasha': GlossaryText(
      "Dasha (planetary period)",
      "A period of life said to be ruled by one graha. The most used system is Vimshottari, which divides 120 years "
          "among the nine grahas.",
    ),
    'antardasha': GlossaryText(
      "Antardasha (sub-period)",
      "A sub-period within a main dasha (mahadasha). Each mahadasha is split into nine antardashas in proportion to "
          "the lengths of the main periods.",
    ),
    'vimshottari': GlossaryText(
      "Vimshottari",
      "The 120-year dasha system of Parashara. It starts from the ruler of the Moon's birth nakshatra and runs "
          "through the nine grahas in a fixed order.",
    ),
    'gochar': GlossaryText(
      "Gochar (transit)",
      "The current movement of the planets, read against the birth chart. Vedic transit rules mostly count houses "
          "from the Moon sign.",
    ),
    'dosha': GlossaryText(
      "Dosha",
      "A \"fault\" in a chart according to a classical rule, such as Mangal dosha. The texts also list many "
          "cancellations, and a dosha is a label from a rule, not a measured fact.",
    ),
    'mangal_dosha': GlossaryText(
      "Mangal dosha",
      "The rule that Mars in the 1st, 2nd, 4th, 7th, 8th or 12th house troubles marriage. By this rule about half "
          "of all charts qualify before cancellations, and there is no evidence for the claim.",
    ),
    'kaal_sarp': GlossaryText(
      "Kaal Sarp",
      "A pattern in which all seven planets lie on one side of the Rahu-Ketu axis. It is not found in the oldest "
          "classical texts and became popular in the last century.",
    ),
    'sade_sati': GlossaryText(
      "Sade Sati",
      "The roughly seven-and-a-half years Saturn takes to pass through the sign before the Moon sign, the Moon sign "
          "and the sign after it. Most people go through it two or three times in life.",
    ),
    'ayanamsa': GlossaryText(
      "Ayanamsa",
      "The angle between the tropical and the sidereal zodiacs, now about 24 degrees and growing by about one degree "
          "every 72 years. Lahiri is the Indian government's standard value.",
    ),
    'sidereal': GlossaryText(
      "Sidereal zodiac",
      "A zodiac measured from a fixed point among the stars. Vedic astrology uses it.",
    ),
    'tropical': GlossaryText(
      "Tropical zodiac",
      "A zodiac measured from the March equinox, so it follows the seasons. Western astrology uses it.",
    ),
    'ecliptic': GlossaryText(
      "Ecliptic",
      "The Sun's apparent yearly path across the sky. The Moon and planets stay close to it, and the zodiac is "
          "measured along it.",
    ),
    'precession': GlossaryText(
      "Precession",
      "The slow wobble of Earth's axis, completing a circle in about 26,000 years. It makes the equinox point drift "
          "against the stars and causes the ayanamsa.",
    ),
    'equinox': GlossaryText(
      "Equinox",
      "One of the two moments each year, around 20 March and 23 September, when the Sun crosses the celestial "
          "equator and day and night are nearly equal.",
    ),
    'drishti': GlossaryText(
      "Drishti (aspect)",
      "The \"glance\" a graha casts on other signs. Every graha aspects the 7th sign from itself; Mars also the 4th "
          "and 8th, Jupiter the 5th and 9th, and Saturn the 3rd and 10th.",
    ),
    'aspect': GlossaryText(
      "Aspect (Western)",
      "An angle between two planets that Western astrology treats as meaningful: conjunction 0°, sextile 60°, "
          "square 90°, trine 120° and opposition 180°, within an allowed margin called the orb.",
    ),
    'yuti': GlossaryText(
      "Yuti (conjunction)",
      "Two or more grahas in the same sign, or very close in longitude. Tradition says their themes mix.",
    ),
    'vakri': GlossaryText(
      "Vakri (retrograde)",
      "A planet that appears to move backwards through the zodiac. It is an effect of viewing from a moving Earth; "
          "the planet never really reverses.",
    ),
    'asta': GlossaryText(
      "Asta (combust)",
      "A planet so close to the Sun in the sky that it is hidden in the Sun's glare. Classical texts say its "
          "strength is reduced.",
    ),
    'uchcha': GlossaryText(
      "Uchcha (exalted)",
      "The sign in which a graha is said to be strongest, such as the Sun in Mesha or the Moon in Vrishabha.",
    ),
    'neecha': GlossaryText(
      "Neecha (debilitated)",
      "The sign opposite a graha's exaltation, where it is said to be weakest. Other rules can cancel it "
          "(neecha bhanga).",
    ),
    'swakshetra': GlossaryText(
      "Swakshetra (own sign)",
      "A sign ruled by the graha placed in it, such as Mars in Mesha or Venus in Tula. Tradition says the planet "
          "is comfortable there.",
    ),
    'moolatrikona': GlossaryText(
      "Moolatrikona",
      "A sign, or part of a sign, where a graha is said to work at its best after exaltation, such as the Sun in "
          "Simha.",
    ),
    'house_lord': GlossaryText(
      "House lord (bhavesh)",
      "The graha that rules the sign on a house. For example, if Simha is on the 10th house, the Sun is the lord "
          "of the 10th.",
    ),
    'kendra': GlossaryText(
      "Kendra (angle)",
      "The 1st, 4th, 7th and 10th houses, the pillars of the chart. Planets here are said to act strongly.",
    ),
    'trikona': GlossaryText(
      "Trikona (trine)",
      "The 1st, 5th and 9th houses, linked with fortune and dharma. Their lords are considered helpful.",
    ),
    'dusthana': GlossaryText(
      "Dusthana",
      "The 6th, 8th and 12th houses, linked by tradition with illness, obstacles and loss.",
    ),
    'navamsa': GlossaryText(
      "Navamsa (D9)",
      "The divisional chart that splits each sign into nine parts of 3°20′. It is read for marriage and for the "
          "inner strength of planets, and needs an accurate birth time.",
    ),
    'varga': GlossaryText(
      "Varga (divisional chart)",
      "A chart built by dividing each sign into smaller parts, such as the D9 navamsa or the D10 dashamsa. Each "
          "varga is read for one area of life.",
    ),
    'rahu': GlossaryText(
      "Rahu",
      "The Moon's north node, the point where the Moon's orbit crosses the ecliptic going north. It is a point, not "
          "a body, and it moves backwards through the zodiac.",
    ),
    'ketu': GlossaryText(
      "Ketu",
      "The Moon's south node, always exactly opposite Rahu. Eclipses happen when a new or full moon falls near "
          "Rahu or Ketu.",
    ),
    'karaka': GlossaryText(
      "Karaka (significator)",
      "A graha that naturally signifies something, such as Jupiter for children and teachers or Venus for "
          "marriage.",
    ),
    'atmakaraka': GlossaryText(
      "Atmakaraka",
      "In the Jaimini system, the graha with the highest degree within its sign. It is read as the significator "
          "of the soul.",
    ),
    'ashtakavarga': GlossaryText(
      "Ashtakavarga",
      "A point system in which each sign gets benefic points from eight reference points (seven grahas and the "
          "lagna). Signs with more points are said to give better transits.",
    ),
    'shadbala': GlossaryText(
      "Shadbala",
      "The \"six strengths\" of a graha from Parashara, combining position, direction, time, motion, natural "
          "strength and aspects into one score.",
    ),
    'amavasya': GlossaryText(
      "Amavasya (new moon)",
      "The tithi that ends when the Sun and Moon have the same longitude. The Moon is not visible, and the lunar "
          "month ends in the amanta calendar.",
    ),
    'purnima': GlossaryText(
      "Purnima (full moon)",
      "The tithi that ends when the Moon is 180 degrees from the Sun. Many festivals and fasts fall on it.",
    ),
    'sankranti': GlossaryText(
      "Sankranti",
      "The moment the Sun enters a new sidereal sign, beginning a solar month. Makar Sankranti, in mid-January, is "
          "the best known.",
    ),
    'adhik_maas': GlossaryText(
      "Adhik Maas",
      "An extra lunar month added about every 32 months so that the lunar calendar keeps pace with the seasons.",
    ),
    'muhurat': GlossaryText(
      "Muhurat",
      "A time chosen by traditional rules for starting something important. A muhurtam is also a unit of time: "
          "48 minutes, one thirtieth of a day.",
    ),
    'rahu_kaal': GlossaryText(
      "Rahu Kaal",
      "One eighth of the daytime, a different part on each weekday, which custom avoids for new beginnings. It is "
          "calculated from local sunrise and sunset.",
    ),
    'grahan': GlossaryText(
      "Grahan (eclipse)",
      "A solar eclipse, when the Moon blocks the Sun, or a lunar eclipse, when Earth's shadow falls on the Moon. "
          "Never look at a solar eclipse without proper eclipse glasses.",
    ),
    'ashtakoota': GlossaryText(
      "Ashtakoota (Guna Milan)",
      "The traditional eight-part comparison of two Moon charts for marriage, worth 36 points in all. Custom often "
          "calls 18 or more acceptable.",
    ),
    'nadi': GlossaryText(
      "Nadi",
      "The part of Guna Milan worth 8 points, based on the two Moon nakshatras. When both share the same nadi, "
          "custom calls it Nadi dosha.",
    ),
    'hora': GlossaryText(
      "Hora",
      "A planetary hour. The day from sunrise is divided into hours, each ruled by a graha in a fixed order; the "
          "first hora belongs to the lord of the weekday. The word comes from the Greek hōra, \"hour\", as in "
          "horoscope.",
    ),
    'ephemeris': GlossaryText(
      "Ephemeris",
      "A table or program that gives the positions of the Sun, Moon and planets for any moment. Drishti uses its "
          "built-in astronomy engine, based on the VSOP87 planetary theory, which was fitted to NASA data.",
    ),
    'sun_sign': GlossaryText(
      "Sun sign",
      "The sign the Sun was in at birth, used by Western astrology and newspaper columns. In the tropical zodiac it "
          "depends only on the birth date.",
    ),
  },
  lessons: {
    'sky': LessonText(
      "The sky that astrology uses",
      "Astrology starts from something anyone can see: the Sun, the Moon and the planets move against the "
          "background of the stars. Seen from Earth, they all keep close to one path across the sky, called the "
          "ecliptic, because the planets orbit the Sun in nearly the same flat plane.\n\n"
          "A birth chart is a map of where these bodies stood along that path at one moment, seen from one place on "
          "Earth. Drishti calculates those positions on your phone with its built-in astronomy engine, which agrees with NASA's "
          "planetary data to within a few seconds of arc for the years 1900 to 2100. Nothing is looked up on the internet.",
      "Astronomy: the positions are real and can be checked with a telescope. Tradition: the meanings given to them "
          "come from astrology, not from physics.",
    ),
    'zodiac': LessonText(
      "The twelve signs",
      "The ecliptic is a full circle of 360 degrees. Astrology divides it into twelve equal parts of 30 degrees "
          "each, the signs or rashis: Mesha (Aries), Vrishabha (Taurus), Mithuna (Gemini), Karka (Cancer), Simha "
          "(Leo), Kanya (Virgo), Tula (Libra), Vrishchika (Scorpio), Dhanu (Sagittarius), Makara (Capricorn), Kumbha "
          "(Aquarius) and Meena (Pisces).\n\n"
          "Each sign is named after a star group that lies near it, but the signs are equal slices of the circle, "
          "while the constellations behind them have very different sizes. A planet \"in Simha\" simply means its "
          "longitude lies between 120 and 150 degrees.",
      "Astronomy: the ecliptic and the degrees are measurable. Tradition: most historians trace the twelve signs "
          "to Babylonian astronomy, which reached India through Greek texts about 2,000 years ago.",
    ),
    'two_zodiacs': LessonText(
      "Two zodiacs: sidereal and tropical",
      "Where does the circle begin? Western astrology starts Aries at the March equinox, where the Sun crosses the "
          "celestial equator. This is the tropical zodiac, tied to the seasons. Vedic astrology starts Mesha from a "
          "fixed point among the stars. This is the sidereal zodiac.\n\n"
          "Because Earth's axis slowly wobbles (precession), the equinox drifts backwards against the stars by about "
          "one degree every 72 years. Today the two zodiacs are about 24 degrees apart. That gap is the ayanamsa. It "
          "is why your Vedic Sun sign is often one sign earlier than your Western one.",
      "Astronomy: precession is real and measured precisely. Tradition: which starting point is right is a choice; "
          "Lahiri, the Indian government's standard, is the default in this app.",
    ),
    'grahas': LessonText(
      "The nine grahas",
      "Vedic astrology uses nine grahas: Surya (Sun), Chandra (Moon), Mangal (Mars), Budha (Mercury), Guru "
          "(Jupiter), Shukra (Venus), Shani (Saturn), Rahu and Ketu. The word graha means \"that which seizes\", not "
          "\"planet\", which is why the Sun, the Moon and two invisible points are all included.\n\n"
          "Uranus, Neptune and Pluto were found with telescopes from 1781 onwards and are not part of the classical "
          "system; Western astrology uses them. Each graha is linked by tradition with qualities, colours and a day "
          "of the week: Sunday belongs to the Sun, Monday to the Moon, and so on to Saturday and Saturn.",
      "Astronomy: the Sun is a star, the Moon a satellite, and Rahu and Ketu are points, not bodies. Tradition: the "
          "grahas' meanings and their weekdays are astrological conventions.",
    ),
    'nodes': LessonText(
      "Rahu and Ketu",
      "The Moon's orbit is tilted about 5 degrees to the ecliptic, so it crosses the Sun's path at two points. The "
          "northward crossing is Rahu, the southward one is Ketu. They are always exactly opposite each other and "
          "move backwards through the zodiac, completing a circle in about 18.6 years.\n\n"
          "Eclipses can only happen when a new or full moon falls near one of these points, which is why the old "
          "stories tell of Rahu swallowing the Sun or the Moon. Astrologers call them shadow planets and treat them "
          "as powerful, though they have no mass and give no light.",
      "Astronomy: the nodes are real geometric points and predict eclipses exactly. Tradition: the stories and the "
          "effects given to Rahu and Ketu belong to mythology and astrology.",
    ),
    'rashi': LessonText(
      "Your rashi is your Moon sign",
      "In India, when people ask \"What is your rashi?\", they mean the sign the Moon was in at your birth, not the "
          "Sun sign used by Western magazines. The Moon moves fast, about 13 degrees a day, so it changes sign every "
          "two and a half days. Two people born a few days apart can have different rashis even when their Sun is in "
          "the same sign.\n\n"
          "The Moon sign is used for daily horoscopes, for Sade Sati and for many transit rules, because tradition "
          "sees the Moon as the mind. If the Moon was near the edge of a sign on your birth day, the exact birth time "
          "decides which rashi is yours.",
      "Astronomy: the Moon's position and speed are exact. Tradition: that the Moon sign describes the mind is a "
          "belief, not a measured fact.",
    ),
    'nakshatra': LessonText(
      "The 27 nakshatras",
      "Besides the twelve signs, Vedic astrology divides the ecliptic into 27 nakshatras, or lunar mansions, each "
          "13°20′ wide. The Moon passes through roughly one nakshatra a day and completes the circle in about 27.3 "
          "days. Each nakshatra is named after a star or star group near it, such as Rohini (Aldebaran) or Chitra "
          "(Spica), and has a ruling graha and a deity.\n\n"
          "Each nakshatra has four quarters called padas, 3°20′ each, making 108 padas. The pada of your birth Moon "
          "gives the traditional first syllable for a name, and the nakshatra sets where your Vimshottari dasha "
          "begins.",
      "Astronomy: the stars and the Moon's monthly path are real. Tradition: the qualities of each nakshatra and the "
          "naming syllables are cultural conventions, and in India they are older than the twelve signs.",
    ),
    'lagna': LessonText(
      "Lagna: the rising sign",
      "As Earth turns, the whole zodiac appears to rise in the east over one day, so a new sign rises roughly every "
          "two hours. The sign and degree rising on the eastern horizon at your birth is the lagna, or ascendant. It "
          "moves about one degree every four minutes.\n\n"
          "The lagna is the starting point of the chart: it fixes the first house, and every other house is counted "
          "from it. This is why astrology asks for an exact birth time and place. Without a time, Drishti counts the "
          "houses from the Moon sign instead and tells you so.",
      "Astronomy: the rising point is exact geometry for a time and place. Tradition: that it describes the body and "
          "personality is an astrological belief.",
    ),
    'houses': LessonText(
      "The twelve houses",
      "Signs divide the sky; houses divide life. The twelve bhavas are counted from the lagna, and tradition gives "
          "each an area of life: 1st self and body, 2nd family and wealth, 3rd courage and siblings, 4th home and "
          "mother, 5th children and learning, 6th illness and rivals, 7th marriage and partners, 8th longevity and "
          "hidden things, 9th fortune and dharma, 10th work and status, 11th gains and friends, 12th spending, loss "
          "and liberation.\n\n"
          "A planet's house is said to show where its themes play out. The lord of a house is the graha that rules "
          "the sign on it.",
      "Astronomy: houses are a way of dividing the local sky around the horizon. Tradition: their meanings are a "
          "classical scheme from texts such as the Brihat Parashara Hora Shastra.",
    ),
    'chart_styles': LessonText(
      "Reading a kundli: North, South and East",
      "The same chart can be drawn in different ways. The North Indian chart is a diamond: the houses stay fixed, "
          "the lagna is always the top centre box, and numbers show which sign is in each house. The South Indian "
          "chart is a square of twelve boxes: the signs stay fixed, with Meena at the top left, and the lagna is "
          "marked inside its sign. The East Indian chart also fixes the signs, with Mesha at the top centre.\n\n"
          "None of this changes the calculation. They are only layouts of the same positions, and you can switch "
          "between them in Settings.",
      "Astronomy: nothing differs; the positions are identical. Tradition: the styles are regional habits of "
          "drawing the same information.",
    ),
    'tithi': LessonText(
      "Tithi: the lunar day",
      "A tithi is the time the Moon takes to gain 12 degrees on the Sun. In one lunar month the Moon gains a full "
          "360 degrees, so there are 30 tithis: 15 in the bright half (Shukla paksha), from new moon to full moon, "
          "and 15 in the dark half (Krishna paksha), back to the new moon.\n\n"
          "Because the Moon's speed varies, a tithi lasts anywhere from about 20 to 27 hours, so it does not match "
          "the solar day. A tithi can begin and end within one day, or span two sunrises. Festivals are fixed by the "
          "tithi at sunrise or at a set time of day.",
      "Astronomy: tithis are exact Sun-Moon angles and can be calculated to the minute. Tradition: whether a tithi "
          "is good for an activity is a matter of custom.",
    ),
    'panchang': LessonText(
      "The panchang's five limbs",
      "Panchang means \"five limbs\". For any day and place it lists: vara, the weekday; tithi, the lunar day; "
          "nakshatra, the Moon's star; yoga, from the sum of the Sun's and Moon's longitudes; and karana, half of a "
          "tithi. Most panchangs also give sunrise, sunset, Rahu Kaal and the lunar month.\n\n"
          "All five limbs come from the positions of the Sun and the Moon, so a panchang can be calculated precisely "
          "for any city. That is why Drishti computes it on your phone for your own location instead of copying a "
          "printed almanac made for another city.",
      "Astronomy: every limb is a measurable Sun-Moon quantity. Tradition: the auspicious or inauspicious labels "
          "attached to them are customs.",
    ),
    'two_yogas': LessonText(
      "Yoga: one word, two meanings",
      "In astrology the word yoga is used in two quite different ways. In the panchang, yoga is one of the five "
          "limbs: add the longitudes of the Sun and the Moon, divide the circle into 27 parts of 13°20′, and you get "
          "one of 27 yogas such as Vishkambha or Siddhi.\n\n"
          "In a birth chart, a yoga is a combination of placements that the classical texts describe with a result, "
          "such as Gajakesari yoga (Jupiter in a kendra from the Moon) or a Raja yoga (lords of kendra and trikona "
          "houses joined). Neither is the physical practice of yoga, which shares the same root word, meaning "
          "\"joining\".",
      "Astronomy: the panchang yoga is a precise calculation. Tradition: chart yogas and their promised results are "
          "classical rules that have not been tested scientifically.",
    ),
    'months': LessonText(
      "Lunar months and Sankranti",
      "Indian calendars use two kinds of month. A solar month begins at Sankranti, the moment the Sun enters a new "
          "sidereal sign; Makar Sankranti in mid-January is the best known. A lunar month runs from one new moon to "
          "the next (amanta, used in the south and west) or from one full moon to the next (purnimanta, used in much "
          "of the north), so the same day can carry two different month names.\n\n"
          "Twelve lunar months are about 11 days shorter than a solar year, so roughly every 32 months an extra "
          "month, Adhik Maas, is added to keep festivals in their seasons.",
      "Astronomy: the cycles of the Sun and Moon are exact. Tradition: the month names, the two reckonings and the "
          "rules for the extra month are calendar conventions.",
    ),
    'retrograde': LessonText(
      "Retrograde planets",
      "Sometimes a planet seems to stop and move backwards through the zodiac for weeks or months. This is "
          "retrograde motion, vakri in Sanskrit. The planet does not really reverse. Earth, on its faster inner "
          "orbit, overtakes an outer planet, or an inner planet overtakes Earth, and the line of sight swings "
          "backwards, just as a slower car seems to drift back when you pass it.\n\n"
          "The Sun and Moon are never retrograde, and Rahu and Ketu always move backwards. Astrologers say a "
          "retrograde planet acts in a more inward or delayed way.",
      "Astronomy: retrograde motion is an exact, predictable effect of watching from a moving Earth. Tradition: its "
          "effects on people are an astrological claim.",
    ),
    'combustion': LessonText(
      "Combustion: planets near the Sun",
      "When a planet comes close to the Sun in the sky, it is lost in the Sun's glare and cannot be seen. Classical "
          "astrology calls such a planet asta, or combust, and says its strength is reduced. The distance differs by "
          "planet: the Moon is usually taken as combust within 12 degrees of the Sun, and Jupiter within 11.\n\n"
          "Mercury and Venus never stray far from the Sun, so they are often combust. Combustion is one of many "
          "factors in judging a planet; a combust planet is not \"bad\" on its own.",
      "Astronomy: the planet really is hidden by sunlight, which ancient observers noticed. Tradition: that this "
          "weakens the planet's results is an astrological rule.",
    ),
    'dignity': LessonText(
      "Dignity: exalted, own sign, debilitated",
      "Tradition says each graha is strongest in some signs and weakest in others. It is exalted (uchcha) in one "
          "sign, such as the Sun in Mesha or Jupiter in Karka, and debilitated (neecha) in the opposite sign, such "
          "as the Sun in Tula. A planet is also comfortable in the signs it rules, its own signs (swakshetra), and "
          "in its moolatrikona sign.\n\n"
          "Astrologers weigh dignity together with house, aspects and dasha. A debilitated planet can be \"cancelled\" "
          "by other rules (neecha bhanga), a reminder that no single factor decides a reading.",
      "Astronomy: these are just sign positions. Tradition: exaltation and debilitation are classical tables, much "
          "the same in most texts, with no physical basis.",
    ),
    'aspects': LessonText(
      "Aspects: how planets look at each other",
      "In Vedic astrology every graha casts a full drishti, or glance, on the 7th sign from itself. Mars also "
          "aspects the 4th and 8th, Jupiter the 5th and 9th, and Saturn the 3rd and 10th. Many traditions give Rahu "
          "and Ketu the 5th and 9th. These aspects are counted by whole signs.\n\n"
          "Western astrology uses angles instead: conjunction (0°), sextile (60°), square (90°), trine (120°) and "
          "opposition (180°), each with an allowed margin called the orb. Both systems describe how planets are said "
          "to influence each other across the chart.",
      "Astronomy: the angles between planets are exact. Tradition: which angles matter, and what they mean, differ "
          "between systems, which shows they are conventions.",
    ),
    'dasha': LessonText(
      "Dasha: the planetary periods",
      "The most used timing system in Vedic astrology is the Vimshottari dasha, a 120-year cycle divided among the "
          "nine grahas: Ketu 7 years, Venus 20, Sun 6, Moon 10, Mars 7, Rahu 18, Jupiter 16, Saturn 19 and Mercury "
          "17.\n\n"
          "The cycle starts from the Moon's nakshatra at birth. Each nakshatra has a ruler, and the part of the "
          "nakshatra the Moon still had to cross decides how much of that ruler's period remained. From there the "
          "periods follow in a fixed order. Astrologers read life events against the period running at the time.",
      "Astronomy: the start depends only on the Moon's exact position. Tradition: the 120-year scheme and its "
          "period lengths come from classical texts; there is no physical reason for these numbers.",
    ),
    'sub_periods': LessonText(
      "Antardasha: periods within periods",
      "Each mahadasha, or main period, is divided into nine antardashas, or sub-periods, in the same order and in "
          "proportion to the main periods. For example, the Jupiter antardasha within a Saturn mahadasha lasts "
          "19 × 16 ÷ 120 years, a little over two and a half years. Each antardasha splits again into "
          "pratyantardashas, and so on.\n\n"
          "Astrologers read the main period as the broad theme and the sub-periods as finer timing. Because the start "
          "depends on the Moon's exact degree, a few minutes' error in the birth time can shift the dates by weeks.",
      "Astronomy: the arithmetic is exact. Tradition: the idea that each period brings its planet's results is a "
          "belief that has not been shown to predict events.",
    ),
    'gochar': LessonText(
      "Gochar: transits",
      "Gochar means the movement of the planets now, compared with your birth chart. Traditional transit rules "
          "mostly count from the Moon sign: for example, Jupiter passing the 2nd, 5th, 7th, 9th or 11th sign from the "
          "Moon is called favourable, while other houses are mixed.\n\n"
          "Slow planets matter most in this system because they stay long in one sign: Saturn about two and a half "
          "years, Jupiter about a year, Rahu and Ketu about eighteen months. The Moon changes sign every two to "
          "three days, which is why daily horoscopes follow it.",
      "Astronomy: transits are the real current positions. Tradition: which positions are good or bad is a "
          "classical set of rules.",
    ),
    'sade_sati': LessonText(
      "Sade Sati without the fear",
      "Sade Sati, \"seven and a half\", is the time Saturn takes to pass through three signs: the one before your "
          "Moon sign, your Moon sign and the one after. Saturn spends about two and a half years in each sign, so "
          "this lasts about seven and a half years, and it comes round every 29 to 30 years. Most people live "
          "through it two or three times.\n\n"
          "Tradition calls it a demanding period that teaches patience and discipline. Many people achieve a great "
          "deal during their Sade Sati. Nothing in it is fixed; the app shows the dates so you can understand the "
          "term, not so you fear it.",
      "Astronomy: Saturn's 29.5-year orbit makes the dates exact. Tradition: the hardships linked to it have not "
          "been shown in any study.",
    ),
    'navamsa': LessonText(
      "Divisional charts and the navamsa",
      "A divisional chart, or varga, divides each sign into smaller parts and builds a new chart from them. The "
          "navamsa (D9) divides each sign into nine parts of 3°20′, the same size as a nakshatra pada. It is the most "
          "used varga and is read for marriage and for the inner strength of planets. Others include the D10 for "
          "career and the D7 for children.\n\n"
          "Because the parts are small, divisional charts need an accurate birth time: the navamsa lagna changes about "
          "every 13 minutes, and the higher charts change faster still.",
      "Astronomy: vargas are arithmetic on the same positions, not new observations. Tradition: what each varga "
          "signifies comes from Parashara's school.",
    ),
    'doshas': LessonText(
      "Doshas: what the word really means",
      "A dosha is a \"fault\" in a chart according to a classical rule. Mangal dosha is said to occur when Mars is "
          "in the 1st, 2nd, 4th, 7th, 8th or 12th house; by that rule about half of all charts qualify from the "
          "lagna alone. Kaal Sarp is said to occur when all planets lie on one side of the Rahu-Ketu axis; it is not "
          "found in the oldest classical texts.\n\n"
          "The same texts list many cancellations, and astrologers disagree on the details. A dosha is a label from a "
          "rule, not a measured fact about a person or a marriage.",
      "Astronomy: the positions behind a dosha are exact. Tradition: the doshas and their claimed effects are not "
          "supported by evidence, and fear of them should never decide a marriage.",
    ),
    'matching': LessonText(
      "Kundli matching",
      "Traditional matching, Ashtakoota or Guna Milan, compares the Moon nakshatras and signs of two people in "
          "eight parts: Varna, Vashya, Tara, Yoni, Graha Maitri, Gana, Bhakoot and Nadi, worth 1 to 8 points each and "
          "36 in all. Custom often calls 18 or more acceptable. South India uses a related system, the ten "
          "poruthams.\n\n"
          "Because it uses only the two Moon positions, every couple with the same pair of nakshatras gets the same "
          "score, whoever they are. Careful astrologers also look at the full charts, and stress that understanding, "
          "shared values and health matter far more than points.",
      "Astronomy: the Moon positions are exact. Tradition: the points system is a custom, and there is no evidence "
          "that guna scores predict a happy marriage.",
    ),
    'muhurat': LessonText(
      "Muhurat: choosing a time",
      "A muhurat is a time chosen for starting something important: a wedding, a house-warming, a journey. The "
          "classical rules, gathered in texts such as the Muhurta Chintamani, look at the tithi, weekday, "
          "nakshatra, yoga and rising sign, and avoid periods such as Rahu Kaal.\n\n"
          "A muhurtam is also a unit of time: one thirtieth of a day, or 48 minutes. Abhijit muhurat, around local "
          "noon, is traditionally good for most work. Choosing a time together can help a family feel ready and plan "
          "well, which has real value whatever one believes about the stars.",
      "Astronomy: every factor is a precise calculation for your place. Tradition: that a time is lucky or unlucky "
          "is a cultural belief.",
    ),
    'eclipses': LessonText(
      "Eclipses",
      "A solar eclipse happens when the Moon passes between the Sun and Earth, at a new moon near Rahu or Ketu. A "
          "lunar eclipse happens when Earth's shadow falls on the Moon, at a full moon near the nodes. There are "
          "between four and seven eclipses every year, but each one is visible from only part of the world.\n\n"
          "Indian tradition keeps a sutak period before an eclipse, with fasting, bathing and prayer. Science adds "
          "one firm rule: never look at a solar eclipse without proper eclipse glasses, as it can permanently damage "
          "the eyes. A lunar eclipse is safe to watch.",
      "Astronomy: eclipses are predicted to the second, centuries ahead. Tradition: sutak and the effects given to "
          "eclipses are religious and astrological customs.",
    ),
    'western': LessonText(
      "Western astrology in brief",
      "Western astrology uses the tropical zodiac, so its signs follow the seasons. It puts more weight on the Sun "
          "sign, which is why newspaper columns go by birthdays, and it includes Uranus, Neptune and Pluto. It reads "
          "aspects by exact angles and often uses house systems such as Placidus, which divide the sky "
          "unevenly.\n\n"
          "For timing it uses transits, progressions and solar returns rather than dashas. The two systems often give "
          "different pictures of the same person, a useful reminder that astrology is a family of traditions, not "
          "one fixed science.",
      "Astronomy: both systems use the same real planets. Tradition: their rules and meanings differ, and neither "
          "has been confirmed by controlled tests.",
    ),
    'birth_time': LessonText(
      "Why the birth time matters",
      "The lagna moves about one degree every four minutes, the navamsa lagna changes about every 13 minutes, and "
          "the dasha dates move by about three days for every minute of error. So a time written as \"around 10\" "
          "can change the houses, the divisional charts and the timing.\n\n"
          "The best source is a hospital or birth record; family memory is often rounded to the nearest quarter or "
          "half hour. If you are unsure, mark the time as approximate in the profile, and the app shows which "
          "results depend on it. Rectification tries to adjust the time from past events, but it is an estimate, "
          "not a proof.",
      "Astronomy: these sensitivities are simple arithmetic. Tradition: what the houses and periods mean is "
          "astrology.",
    ),
    'evidence': LessonText(
      "What the evidence says",
      "Astrology has been tested. In a double-blind study published in Nature in 1985, astrologers could not match "
          "birth charts to personality profiles better than chance. In 2009 a study in India led by Jayant Narlikar "
          "found that astrologers could not tell the charts of gifted children from those of children with "
          "intellectual disability better than chance. Many people still find astrology meaningful as culture, "
          "reflection and a shared language.\n\n"
          "A healthy way to use it: enjoy it, learn its history, use it to think about your life, and never let it "
          "replace a doctor, a lawyer, careful planning or your own judgement.",
      "Astronomy: the calculations in this app are precise. Tradition: the interpretations are cultural beliefs, "
          "which is why Drishti says \"according to this calculation\".",
    ),
  },
);
