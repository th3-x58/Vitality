enum AppLanguage {
  en('en', 'EN', 'English'),
  hi('hi', 'हिं', 'हिन्दी'),
  mr('mr', 'म', 'मराठी');

  const AppLanguage(this.code, this.shortLabel, this.nativeName);
  final String code;
  final String shortLabel;
  final String nativeName;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (e) => e.code == code,
      orElse: () => AppLanguage.en,
    );
  }
}

/// Complete app localization dictionary for English, Hindi, and Marathi.
class AppStrings {
  const AppStrings(this.lang);
  final AppLanguage lang;

  String tr(String key) {
    final map = _uiStrings[key];
    if (map == null) return key;
    return map[lang] ?? map[AppLanguage.en] ?? key;
  }

  String exerciseName(String id, String fallback) {
    if (lang == AppLanguage.en) return fallback;
    final entry = _exerciseNames[id];
    if (entry == null) return fallback;
    return entry[lang] ?? fallback;
  }

  String categoryName(String category) {
    if (lang == AppLanguage.en) return category;
    final entry = _categoryNames[category];
    if (entry == null) return category;
    return entry[lang] ?? category;
  }

  String hurrayDone(String exName) {
    return switch (lang) {
      AppLanguage.en => 'Hurray! $exName is done. Onto the next!',
      AppLanguage.hi => 'शाबाश! $exName पूरा हुआ। अब अगले अभ्यास पर चलें!',
      AppLanguage.mr => 'शाब्बास! $exName पूर्ण झाले. आता पुढच्या व्यायामाकडे!',
    };
  }

  String restDoneResume(String exName) {
    return switch (lang) {
      AppLanguage.en => 'Rest complete — resuming $exName.',
      AppLanguage.hi => 'आराम पूरा हुआ — $exName फिर से जारी है।',
      AppLanguage.mr => 'विश्रांती पूर्ण — $exName पुन्हा सुरू करत आहोत.',
    };
  }

  String phaseLabel(String phaseKey) {
    final map = _phaseCues[phaseKey];
    if (map == null) return phaseKey;
    return map[lang] ?? map[AppLanguage.en] ?? phaseKey;
  }

  static const Map<String, Map<AppLanguage, String>> _uiStrings = {
    'tab_profile': {
      AppLanguage.en: 'Profile',
      AppLanguage.hi: 'प्रोफ़ाइल',
      AppLanguage.mr: 'प्रोफाइल',
    },
    'tab_plan': {
      AppLanguage.en: 'Action Plan',
      AppLanguage.hi: 'एक्शन प्लान',
      AppLanguage.mr: 'अॅक्शन प्लॅन',
    },
    'tab_tracker': {
      AppLanguage.en: 'Tracker',
      AppLanguage.hi: 'ट्रैकर',
      AppLanguage.mr: 'ट्रॅकर',
    },
    'tab_nourish': {
      AppLanguage.en: 'Nourish',
      AppLanguage.hi: 'पोषण',
      AppLanguage.mr: 'पोषण',
    },
    'tagline': {
      AppLanguage.en: 'Move Better. Live Stronger.',
      AppLanguage.hi: 'बेहतर चलें। मजबूत जिएं।',
      AppLanguage.mr: 'चांगले चाला. सक्षम जगा.',
    },
    'gentle_motto': {
      AppLanguage.en: 'Small steady steps today. Kindness to your body.',
      AppLanguage.hi: 'आज छोटे-छोटे स्थिर कदम। अपने शरीर के प्रति सहज रहें।',
      AppLanguage.mr: 'आज छोटी पण सातत्यपूर्ण पावले. शरीराशी सुसंवाद राखा.',
    },
    'todays_workout': {
      AppLanguage.en: "TODAY'S WORKOUT",
      AppLanguage.hi: 'आज का व्यायाम',
      AppLanguage.mr: 'आजचा व्यायाम',
    },
    'start_workout': {
      AppLanguage.en: 'Start Workout',
      AppLanguage.hi: 'व्यायाम शुरू करें',
      AppLanguage.mr: 'व्यायाम सुरू करा',
    },
    'train_again': {
      AppLanguage.en: 'Train Again',
      AppLanguage.hi: 'फिर से करें',
      AppLanguage.mr: 'पुन्हा करा',
    },
    'weekly_programme': {
      AppLanguage.en: 'This Week',
      AppLanguage.hi: 'इस सप्ताह की योजना',
      AppLanguage.mr: 'या आठवड्याचे नियोजन',
    },
    'exercise_sequence': {
      AppLanguage.en: 'Exercise Sequence',
      AppLanguage.hi: 'अभ्यास क्रम',
      AppLanguage.mr: 'व्यायामाचा क्रम',
    },
    'tap_to_preview': {
      AppLanguage.en: 'Tap any exercise to view animation & instructions',
      AppLanguage.hi: 'एनिमेशन और निर्देश देखने के लिए अभ्यास पर टैप करें',
      AppLanguage.mr: 'अॅनिमेशन व सूचना पाहण्यासाठी व्यायामावर टॅप करा',
    },
    'library': {
      AppLanguage.en: 'Library',
      AppLanguage.hi: 'लाइब्रेरी',
      AppLanguage.mr: 'संग्रह',
    },
    'start': {
      AppLanguage.en: 'START',
      AppLanguage.hi: 'शुरू करें',
      AppLanguage.mr: 'सुरू करा',
    },
    'pause': {
      AppLanguage.en: 'PAUSE',
      AppLanguage.hi: 'रोकें',
      AppLanguage.mr: 'थांबवा',
    },
    'resume': {
      AppLanguage.en: 'RESUME',
      AppLanguage.hi: 'जारी रखें',
      AppLanguage.mr: 'पुन्हा सुरू',
    },
    'rest': {
      AppLanguage.en: 'REST',
      AppLanguage.hi: 'आराम',
      AppLanguage.mr: 'विश्रांती',
    },
    'skip': {
      AppLanguage.en: 'SKIP',
      AppLanguage.hi: 'छोड़ें',
      AppLanguage.mr: 'वगळा',
    },
    'previous': {
      AppLanguage.en: 'PREVIOUS',
      AppLanguage.hi: 'पिछला',
      AppLanguage.mr: 'मागील',
    },
    'finish_set': {
      AppLanguage.en: 'FINISH SET',
      AppLanguage.hi: 'सेट पूरा करें',
      AppLanguage.mr: 'सेट पूर्ण करा',
    },
    'next_set': {
      AppLanguage.en: 'RESUME SET',
      AppLanguage.hi: 'सेट जारी रखें',
      AppLanguage.mr: 'सेट सुरू ठेवा',
    },
    'finish_workout': {
      AppLanguage.en: 'FINISH WORKOUT',
      AppLanguage.hi: 'व्यायाम समाप्त करें',
      AppLanguage.mr: 'व्यायाम पूर्ण करा',
    },
    'daily': {
      AppLanguage.en: 'DAILY',
      AppLanguage.hi: 'दैनिक',
      AppLanguage.mr: 'दैनिक',
    },
    'weekly': {
      AppLanguage.en: 'WEEKLY',
      AppLanguage.hi: 'साप्ताहिक',
      AppLanguage.mr: 'साप्ताहिक',
    },
    'weekly_summary': {
      AppLanguage.en: 'WEEKLY SUMMARY',
      AppLanguage.hi: 'साप्ताहिक सारांश',
      AppLanguage.mr: 'साप्ताहिक गोषवारा',
    },
    'coming_soon': {
      AppLanguage.en: 'COMING SOON',
      AppLanguage.hi: 'जल्द आ रहा है',
      AppLanguage.mr: 'लवकरच येत आहे',
    },
    'nourish_subtitle': {
      AppLanguage.en: 'Better Nutrition. Stronger Living.',
      AppLanguage.hi: 'बेहतर पोषण। स्वस्थ जीवन।',
      AppLanguage.mr: 'उत्तम पोषण. सक्षम जीवन.',
    },
    'nourish_headline': {
      AppLanguage.en: 'Your everyday guide to better nutrition.',
      AppLanguage.hi: 'बेहतर पोषण के लिए आपका दैनिक मार्गदर्शक।',
      AppLanguage.mr: 'उत्तम पोषणासाठी तुमचा दैनंदिन मार्गदर्शक.',
    },
    'nourish_intro': {
      AppLanguage.en:
          "Good movement builds strength. Good nutrition helps sustain it. We're preparing a smarter way to bring both together.",
      AppLanguage.hi:
          'अच्छा व्यायाम शक्ति बनाता है और अच्छा पोषण उसे बनाए रखता है। हम दोनों को जोड़ने का एक सरल तरीका तैयार कर रहे हैं।',
      AppLanguage.mr:
          'चांगल्या हालचालीमुळे ताकद वाढते आणि योग्य पोषण ती टिकवून ठेवते. आम्ही दोन्हींचा संगम करणारी सोपी प्रणाली तयार करत आहोत.',
    },
    'edit_profile': {
      AppLanguage.en: 'Refine Profile',
      AppLanguage.hi: 'प्रोफ़ाइल बदलें',
      AppLanguage.mr: 'प्रोफाइल बदला',
    },
    'regenerate_plan': {
      AppLanguage.en: 'Refresh Plan',
      AppLanguage.hi: 'योजना अपडेट करें',
      AppLanguage.mr: 'योजना ताजी करा',
    },
    'generate_action_plan': {
      AppLanguage.en: 'GENERATE MY ACTION PLAN',
      AppLanguage.hi: 'मेरा एक्शन प्लान बनाएं',
      AppLanguage.mr: 'माझा अॅक्शन प्लॅन तयार करा',
    },
    'language': {
      AppLanguage.en: 'App Language',
      AppLanguage.hi: 'ऐप भाषा',
      AppLanguage.mr: 'अॅप भाषा',
    },
    'session_recorded': {
      AppLanguage.en: 'SESSION RECORDED',
      AppLanguage.hi: 'सत्र सहेजा गया',
      AppLanguage.mr: 'सत्र जतन झाले',
    },
    'steady_work': {
      AppLanguage.en: 'Gentle, steady progress today.',
      AppLanguage.hi: 'आज सहज और निरंतर प्रगति हुई।',
      AppLanguage.mr: 'आज शांत आणि सातत्यपूर्ण प्रगती झाली.',
    },
    'done_back_plan': {
      AppLanguage.en: 'Done & Return to Plan',
      AppLanguage.hi: 'पूरा हुआ · योजना पर लौटें',
      AppLanguage.mr: 'पूर्ण · योजनेकडे परत जा',
    },
    'paused_at': {
      AppLanguage.en: 'Exercise paused at',
      AppLanguage.hi: 'अभ्यास यहाँ रुका है:',
      AppLanguage.mr: 'व्यायाम येथे थांबला आहे:',
    },
    'how_to_do': {
      AppLanguage.en: 'How to Do It',
      AppLanguage.hi: 'अभ्यास कैसे करें',
      AppLanguage.mr: 'व्यायाम कसा करावा',
    },
    'targeted_benefits': {
      AppLanguage.en: 'Targeted Muscles & Benefits',
      AppLanguage.hi: 'लक्षित मांसपेशियां व लाभ',
      AppLanguage.mr: 'लक्ष्यित स्नायू व फायदे',
    },
    'safety_mistakes': {
      AppLanguage.en: 'Safety, Mistakes & Variations',
      AppLanguage.hi: 'सुरक्षा, आम गलतियां व विकल्प',
      AppLanguage.mr: 'सुरक्षितता, सामान्य चुका व पर्याय',
    },
    'breathing': {
      AppLanguage.en: 'Breathing',
      AppLanguage.hi: 'सांस लेने का तरीका',
      AppLanguage.mr: 'श्वासोच्छ्वास',
    },
    'avoid_mistakes': {
      AppLanguage.en: 'Avoid',
      AppLanguage.hi: 'इनसे बचें',
      AppLanguage.mr: 'टाळा',
    },
    'easier': {
      AppLanguage.en: 'Easier',
      AppLanguage.hi: 'सरल विकल्प',
      AppLanguage.mr: 'सोपा पर्याय',
    },
    'harder': {
      AppLanguage.en: 'Harder',
      AppLanguage.hi: 'उन्नत विकल्प',
      AppLanguage.mr: 'अधिक आव्हानात्मक',
    },
    'form_cues_tap': {
      AppLanguage.en: 'Form Cues (tap to enlarge full guide)',
      AppLanguage.hi: 'अभ्यास निर्देश (पूरा गाइड बड़ा देखने के लिए टैप करें)',
      AppLanguage.mr: 'व्यायामाच्या सूचना (संपूर्ण मार्गदर्शक मोठ्याने पाहण्यासाठी टॅप करा)',
    },
    'legend_primary': {
      AppLanguage.en: 'Primary',
      AppLanguage.hi: 'मुख्य',
      AppLanguage.mr: 'मुख्य',
    },
    'legend_support': {
      AppLanguage.en: 'Support',
      AppLanguage.hi: 'सहायक',
      AppLanguage.mr: 'सहाय्यक',
    },
    'legend_neutral': {
      AppLanguage.en: 'Neutral',
      AppLanguage.hi: 'सामान्य',
      AppLanguage.mr: 'इतर',
    },
  };

  static const Map<String, Map<AppLanguage, String>> _categoryNames = {
    'Warm-up exercises': {
      AppLanguage.hi: 'वार्म-अप अभ्यास',
      AppLanguage.mr: 'वॉर्म-अप व्यायाम',
    },
    'Joint mobility': {
      AppLanguage.hi: 'जोड़ों की गतिशीलता',
      AppLanguage.mr: 'सांध्यांची लवचिकता',
    },
    'Dynamic stretching': {
      AppLanguage.hi: 'डायनामिक स्ट्रेचिंग',
      AppLanguage.mr: 'डायनॅमिक स्ट्रेचिंग',
    },
    'Static stretching': {
      AppLanguage.hi: 'स्टैटिक स्ट्रेचिंग',
      AppLanguage.mr: 'स्थिर स्ट्रेचिंग',
    },
    'Core stability': {
      AppLanguage.hi: 'कोर स्थिरता',
      AppLanguage.mr: 'कोर स्थैर्य',
    },
    'Lower-body strength': {
      AppLanguage.hi: 'निचले शरीर की शक्ति',
      AppLanguage.mr: 'खालच्या शरीराची ताकद',
    },
    'Upper-body strength': {
      AppLanguage.hi: 'ऊपरी शरीर की शक्ति',
      AppLanguage.mr: 'वरच्या शरीराची ताकद',
    },
    'Back strengthening': {
      AppLanguage.hi: 'पीठ को मजबूत बनाना',
      AppLanguage.mr: 'पाठीच्या स्नायूंची ताकद',
    },
    'Functional movements': {
      AppLanguage.hi: 'दैनिक कार्यात्मक अभ्यास',
      AppLanguage.mr: 'दैनंदिन कार्यक्षम हालचाली',
    },
    'Cardiovascular exercises': {
      AppLanguage.hi: 'हृदय एवं सहनशक्ति (कार्डियो)',
      AppLanguage.mr: 'हृदय व दमसास (कार्डिओ)',
    },
    'Balance and coordination': {
      AppLanguage.hi: 'संतुलन और समन्वय',
      AppLanguage.mr: 'समतोल व समन्वय',
    },
    'Cool-down and recovery': {
      AppLanguage.hi: 'कूल-डाउन और रिकवरी',
      AppLanguage.mr: 'कूल-डाउन व विश्रांती',
    },
  };

  static const Map<String, Map<AppLanguage, String>> _phaseCues = {
    'squat_down': {
      AppLanguage.en: 'Hinge hips back & lower gently',
      AppLanguage.hi: 'कूल्हों को पीछे झुकाते हुए धीरे नीचे आएं',
      AppLanguage.mr: 'कंबर मागे नेऊन हळूवार खाली बसा',
    },
    'squat_up': {
      AppLanguage.en: 'Drive evenly through feet to stand',
      AppLanguage.hi: 'पैरों पर समान दबाव देकर सीधे खड़े हों',
      AppLanguage.mr: 'पायांवर समान भार देऊन सरळ उभे राहा',
    },
    'bridge_up': {
      AppLanguage.en: 'Press heels & lift hips smoothly',
      AppLanguage.hi: 'एड़ियों को दबाकर कूल्हे धीरे ऊपर उठाएं',
      AppLanguage.mr: 'टाचा दाबून कंबर हळूवार वर उचला',
    },
    'bridge_down': {
      AppLanguage.en: 'Lower spine & hips with control',
      AppLanguage.hi: 'रीढ़ और कूल्हों को नियंत्रण के साथ नीचे लाएं',
      AppLanguage.mr: 'पाठ आणि कंबर नियंत्रणाने खाली आणा',
    },
    'extend': {
      AppLanguage.en: 'Extend smoothly with steady core',
      AppLanguage.hi: 'कोर को स्थिर रखते हुए धीरे फैलाएं',
      AppLanguage.mr: 'पोट स्थिर ठेवून हात-पाय हळू लांब करा',
    },
    'return': {
      AppLanguage.en: 'Return calmly to neutral start',
      AppLanguage.hi: 'शांति से प्रारंभिक स्थिति में लौटें',
      AppLanguage.mr: 'शांतपणे सुरुवातीच्या स्थितीत या',
    },
    'push_in': {
      AppLanguage.en: 'Bend elbows slowly toward support',
      AppLanguage.hi: 'कोहनियों को धीरे मोड़ते हुए आगे झुकें',
      AppLanguage.mr: 'कोपर हळूवार वाकवून पुढे झुकवा',
    },
    'push_out': {
      AppLanguage.en: 'Press away smoothly without locking',
      AppLanguage.hi: 'बिना झटके के सहजता से पीछे धकेलें',
      AppLanguage.mr: 'झटका न देता हळूवार मागे ढकला',
    },
    'breathe': {
      AppLanguage.en: 'Hold calmly & breathe evenly',
      AppLanguage.hi: 'स्थिर रहें और शांत श्वास लें',
      AppLanguage.mr: 'स्थिर राहा आणि संथ श्वास घ्या',
    },
    'march': {
      AppLanguage.en: 'Alternate knees & arms rhythmically',
      AppLanguage.hi: 'लयबद्ध तरीके से घुटने और हाथ बारी-बारी उठाएं',
      AppLanguage.mr: 'लयबद्ध पद्धतीने गुडघे व हात आलटून-पालटून उचला',
    },
  };

  static const Map<String, Map<AppLanguage, String>> _exerciseNames = {
    'marching_in_place': {AppLanguage.hi: 'एक ही स्थान पर मार्चिंग', AppLanguage.mr: 'जागेवरच मार्चिंग'},
    'arm_swings_shoulder_rolls': {AppLanguage.hi: 'बांह घुमाव व कंधे रोल', AppLanguage.mr: 'हात व खांदे गोल फिरवणे'},
    'standing_trunk_twists': {AppLanguage.hi: 'खड़े होकर धड़ मोड़ना', AppLanguage.mr: 'उभे राहून धड वळवणे'},
    'knee_lifts_warm_up': {AppLanguage.hi: 'बारी-बारी घुटना उठाना', AppLanguage.mr: 'आलटून-पालटून गुडघे उचलणे'},
    'toe_taps_heel_digs': {AppLanguage.hi: 'पंजे व एड़ी टैप अभ्यास', AppLanguage.mr: 'पायाची बोटे व टाच टॅप'},
    'ankle_circles': {AppLanguage.hi: 'टखने के गोले', AppLanguage.mr: 'घोट्याचे वर्तुळ फिरवणे'},
    'hip_circles': {AppLanguage.hi: 'कूल्हे घुमाव अभ्यास', AppLanguage.mr: 'कंबरेचे वर्तुळ फिरवणे'},
    'cat_cow': {AppLanguage.hi: 'कैट-काउ रीढ़ प्रवाह', AppLanguage.mr: 'कॅट-काऊ पाठीचा व्यायाम'},
    'thoracic_rotations': {AppLanguage.hi: 'ऊपरी पीठ का घुमाव', AppLanguage.mr: 'पाठीच्या वरच्या भागाचे वळण'},
    'wrist_elbow_mobility': {AppLanguage.hi: 'कलाई व कोहनी गतिशीलता', AppLanguage.mr: 'मनगट व कोपराची हालचाल'},
    'leg_swings_forward': {AppLanguage.hi: 'सहारे के साथ पैर झुलाना', AppLanguage.mr: 'आधाराने पाय पुढे-मागे झुलवणे'},
    'world_greatest_stretch_mod': {AppLanguage.hi: 'मॉडिफाइड लंज और रीच', AppLanguage.mr: 'सोपा लंज आणि हात वर घेणे'},
    'dynamic_chest_opener': {AppLanguage.hi: 'सीना व ऊपरी पीठ खोलना', AppLanguage.mr: 'छाती व पाठ मोकळी करणे'},
    'inchworm_walkout': {AppLanguage.hi: 'नियंत्रित फॉरवर्ड वॉकआउट', AppLanguage.mr: 'नियंत्रित पुढे वॉकआउट'},
    'side_bends_reach': {AppLanguage.hi: 'बगल की ओर झुककर खिंचाव', AppLanguage.mr: 'बाजूला झुकून स्ट्रेच'},
    'hamstring_stretch': {AppLanguage.hi: 'बैठकर हैमस्ट्रिंग स्ट्रेच', AppLanguage.mr: 'बसून मांडीचा मागील स्ट्रेच'},
    'calf_stretch': {AppLanguage.hi: 'दीवार के सहारे पिंडली स्ट्रेच', AppLanguage.mr: 'भिंतीच्या आधारे पोटरी स्ट्रेच'},
    'hip_flexor_stretch': {AppLanguage.hi: 'खड़े होकर हिप फ्लेक्सर स्ट्रेच', AppLanguage.mr: 'उभे राहून हिप फ्लेक्सर स्ट्रेच'},
    'chest_doorway_stretch': {AppLanguage.hi: 'हल्का सीना व कंधा स्ट्रेच', AppLanguage.mr: 'सौम्य छाती व खांदा स्ट्रेच'},
    'upper_trapezius_neck_stretch': {AppLanguage.hi: 'गर्दन को बगल में झुकाव स्ट्रेच', AppLanguage.mr: 'मानेचा सौम्य बाजूचा स्ट्रेच'},
    'bird_dog': {AppLanguage.hi: 'बर्ड डॉग कोर अभ्यास', AppLanguage.mr: 'बर्ड डॉग कोर व्यायाम'},
    'dead_bug': {AppLanguage.hi: 'डेड बग कोर अभ्यास', AppLanguage.mr: 'डेड बग कोर व्यायाम'},
    'modified_plank': {AppLanguage.hi: 'मॉडिफाइड प्लैंक होल्ड', AppLanguage.mr: 'सोपा प्लँक होल्ड'},
    'glute_bridge_march': {AppLanguage.hi: 'ग्लूट ब्रिज मार्च', AppLanguage.mr: 'ग्लूट ब्रिज मार्च'},
    'pallof_band_hold': {AppLanguage.hi: 'बैंड एंटी-रोटेशन कोर होल्ड', AppLanguage.mr: 'बँड अँटी-रोटेशन कोर होल्ड'},
    'chair_squats': {AppLanguage.hi: 'कुर्सी स्क्वाट्स', AppLanguage.mr: 'खुर्ची स्क्वॅट्स'},
    'glute_bridges': {AppLanguage.hi: 'ग्लूट ब्रिज', AppLanguage.mr: 'ग्लूट ब्रिज'},
    'calf_raises': {AppLanguage.hi: 'एड़ी उठाना (काफ रेज़)', AppLanguage.mr: 'टाचा उचलणे (काफ रेझ)'},
    'supported_step_ups': {AppLanguage.hi: 'सहारे के साथ स्टेप-अप', AppLanguage.mr: 'आधाराने स्टेप-अप्स'},
    'standing_hip_abduction': {AppLanguage.hi: 'खड़े होकर पैर बगल में उठाना', AppLanguage.mr: 'उभे राहून पाय बाजूला उचलणे'},
    'wall_push_ups': {AppLanguage.hi: 'दीवार पुश-अप्स', AppLanguage.mr: 'भिंतीचे पुश-अप्स'},
    'incline_push_ups': {AppLanguage.hi: 'बेंच / काउंटर पुश-अप्स', AppLanguage.mr: 'बेंच / काउंटर पुश-अप्स'},
    'band_bicep_curls': {AppLanguage.hi: 'रेजिस्टेंस बैंड बाइसेप कर्ल', AppLanguage.mr: 'रेझिस्टन्स बँड बायसेप कर्ल'},
    'band_overhead_press': {AppLanguage.hi: 'नियंत्रित ओवरहेड प्रेस', AppLanguage.mr: 'नियंत्रित ओव्हरहेड प्रेस'},
    'tricep_chair_dips_mod': {AppLanguage.hi: 'कुर्सी ट्राइसेप प्रेस', AppLanguage.mr: 'खुर्ची ट्रायसेप प्रेस'},
    'band_seated_row': {AppLanguage.hi: 'बैंड सीटेड रो (पीठ अभ्यास)', AppLanguage.mr: 'बँड सीटेड रो'},
    'prone_y_t_raises': {AppLanguage.hi: 'इनक्लाइन टी-रेज़', AppLanguage.mr: 'इनक्लाइन टी-रेझ'},
    'superman_alternating': {AppLanguage.hi: 'बारी-बारी बैक एक्सटेंशन', AppLanguage.mr: 'आलटून-पालटून बॅक एक्सटेन्शन'},
    'wall_angels': {AppLanguage.hi: 'वॉल एंजल्स', AppLanguage.mr: 'वॉल एंजल्स'},
    'band_pull_aparts': {AppLanguage.hi: 'बैंड पुल-अपार्ट्स', AppLanguage.mr: 'बँड पुल-अपार्ट्स'},
    'sit_to_stand': {AppLanguage.hi: 'कुर्सी से उठना-बैठना', AppLanguage.mr: 'खुर्चीवरून उठणे-बसणे'},
    'supported_split_squat': {AppLanguage.hi: 'सहारे के साथ स्प्लिट स्क्वाट', AppLanguage.mr: 'आधाराने स्प्लिट स्क्वॅट'},
    'hip_hinge_drill': {AppLanguage.hi: 'हिप हिंग अभ्यास', AppLanguage.mr: 'हिप हिंज सराव'},
    'farmer_carry_walk': {AppLanguage.hi: 'वजन लेकर सीधी चाल', AppLanguage.mr: 'वजन धरून सरळ चालणे'},
    'diagonal_woodchop': {AppLanguage.hi: 'नियंत्रित तिरछा घुमाव', AppLanguage.mr: 'नियंत्रित तिरपे वळण'},
    'gentle_walking': {AppLanguage.hi: 'सहज टहलना (वॉकिंग)', AppLanguage.mr: 'सौम्य चालणे (वॉकिंग)'},
    'brisk_walking': {AppLanguage.hi: 'तेज चाल (ब्रिस्क वॉक)', AppLanguage.mr: 'वेगवान चालणे (ब्रिस्क वॉक)'},
    'stationary_cycling': {AppLanguage.hi: 'स्टेशनरी साइकिलिंग', AppLanguage.mr: 'स्टेशनरी सायकलिंग'},
    'step_touch_cardio': {AppLanguage.hi: 'कम-प्रभाव स्टेप-टच कार्डियो', AppLanguage.mr: 'कमी दाबाचा स्टेप-टच कार्डिओ'},
    'interval_brisk_walk': {AppLanguage.hi: 'इंटरवल तेज चाल', AppLanguage.mr: 'इंटरव्हल वेगवान चालणे'},
    'heel_to_toe_walking': {AppLanguage.hi: 'एड़ी-से-पंजा सीधी चाल', AppLanguage.mr: 'टाच-ते-बोट सरळ चालणे'},
    'supported_single_leg_balance': {AppLanguage.hi: 'सहारे से एक पैर संतुलन', AppLanguage.mr: 'आधाराने एका पायावर समतोल'},
    'weight_shifts_lateral': {AppLanguage.hi: 'दाएं-बाएं वजन संतुलन', AppLanguage.mr: 'डावीकडे-उजवीकडे भार समतोल'},
    'clock_reach_balance': {AppLanguage.hi: 'एक पैर क्लॉक टैप संतुलन', AppLanguage.mr: 'एका पायावर क्लॉक टॅप समतोल'},
    'standing_march_pause': {AppLanguage.hi: 'ठहराव के साथ मार्च संतुलन', AppLanguage.mr: 'थांबून मार्च समतोल'},
    'diaphragmatic_breathing': {AppLanguage.hi: 'गहरी डायाफ्रामिक श्वास', AppLanguage.mr: 'खोल श्वसन अभ्यास'},
    'childs_pose_supported': {AppLanguage.hi: 'सहारे के साथ बालासन विश्राम', AppLanguage.mr: 'आधाराने बालासन विश्रांती'},
    'supine_knee_to_chest': {AppLanguage.hi: 'लेटकर घुटना छाती स्ट्रेच', AppLanguage.mr: 'झोपून गुडघा छातीकडे स्ट्रेच'},
    'supine_gentle_twist': {AppLanguage.hi: 'लेटकर हल्का कमर मोड़', AppLanguage.mr: 'झोपून हलके कंबर वळण'},
    'seated_forward_unwind': {AppLanguage.hi: 'कुर्सी पर आरामदायक विश्राम', AppLanguage.mr: 'खुर्चीवर शांत विश्रांती'},
  };
}
