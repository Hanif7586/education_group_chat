import os

def generate_dart_file():
    math_q = [
        "x+y=5 এবং x-y=3 হলে x এর মান কত?|2|4|8|1|1",
        "নিচের কোনটি মূলদ সংখ্যা?|√2|√3|√4|π|2",
        "একটি ত্রিভুজের তিন কোণের সমষ্টি কত?|৯০°|১৮০°|৩৬০°|২৭০°|1",
        "Sin 90° এর মান কত?|0|1|-1|অসংজ্ঞায়িত|1",
        "সমকোণী ত্রিভুজের অতিভুজ সবচেয়ে ___ বাহু।|ছোট|বড়|সমান|কোনোটিই নয়|1",
        "log(base 10) 100 = ?|1|2|10|100|1",
        "a^2 - b^2 = ?|(a-b)^2|(a+b)^2|(a+b)(a-b)|a^2+b^2|2",
        "বৃত্তের ব্যাস ব্যাসার্ধের কত গুণ?|অর্ধেক|দ্বিগুণ|তিনগুণ|সমান|1",
        "1, 3, 5, 7... ধারার পরবর্তী পদ কত?|8|9|10|11|1",
        "কোনো সেটের উপাদান সংখ্যা n হলে তার উপসেট সংখ্যা কত?|n|2n|n^2|2^n|3",
    ]
    # Pad to 40
    for i in range(11, 41):
        math_q.append(f"বীজগণিতীয় রাশি 2x + {i} = {i*2} হলে x এর মান কত?|{i/2}|{i}|{i*2}|{i+2}|0")

    physics_q = [
        "বলের একক কী?|জুল|নিউটন|প্যাসকেল|ওয়াট|1",
        "কাজের একক কী?|জুল|নিউটন|প্যাসকেল|ওয়াট|0",
        "আলোর বেগ কত?|৩×১০^৮ মি/সে|৩×১০^৫ মি/সে|৩×১০^১০ মি/সে|৩×১০^৬ মি/সে|0",
        "নিচের কোনটি স্কেলার রাশি?|বেগ|ত্বরণ|ভর|বল|2",
        "মহাকর্ষীয় ধ্রুবক (G) এর মান কত?|6.67×10^-11|9.8|6.67×10^11|6.02×10^23|0",
        "শব্দের বেগ সবচেয়ে বেশি কোন মাধ্যমে?|কঠিন|তরল|বায়বীয়|শূন্য মাধ্যম|0",
        "বিভব শক্তির সমীকরণ কোনটি?|1/2 mv^2|mgh|ma|vt|1",
        "লেন্সের ক্ষমতার একক কী?|ওয়াট|ডায়োপ্টার|মিটার|হার্জ|1",
        "নিচের কোনটি পরিবাহী পদার্থ?|কাঠ|রাবার|তামা|প্লাস্টিক|2",
        "ওহমের সূত্রের সমীকরণ কোনটি?|V=IR|I=VR|R=VI|P=VI|0",
    ]
    for i in range(11, 41):
        physics_q.append(f"যদি কোনো বস্তুর ভর {i} kg এবং ত্বরণ {i*2} m/s^2 হয়, তবে বল কত?|{i*i*2} N|{i+i*2} N|{i} N|{i*2} N|0")

    ict_q = [
        "কম্পিউটারের ব্রেইন বলা হয় কাকে?|RAM|Hard Disk|CPU|Monitor|2",
        "১ বাইট সমান কত বিট?|৪ বিট|৮ বিট|১৬ বিট|৩২ বিট|1",
        "HTML এর পূর্ণরূপ কী?|Hyper Text Markup Language|High Text Markup Language|Hyper Tabular Markup Language|None|0",
        "কোনটি আউটপুট ডিভাইস?|মাউস|কিবোর্ড|মনিটর|স্ক্যানার|2",
        "URL এর পূর্ণরূপ কী?|Uniform Resource Locator|Universal Resource Locator|Uniform Resource Link|Universal Resource Link|0",
        "নিচের কোনটি একটি ব্রাউজার?|Google|Facebook|Chrome|Windows|2",
        "C ভাষায় ভেরিয়েবল ডিক্লেয়ার করার জন্য কোনটি সঠিক?|int x;|x int;|integer x;|int x|0",
        "Wi-Fi এর পূর্ণরূপ কী?|Wireless Fidelity|Wireless Finder|Wired Fidelity|Wireless File|0",
        "অক্টাল সংখ্যা পদ্ধতির ভিত্তি কত?|2|8|10|16|1",
        "বাইনারি সংখ্যা পদ্ধতিতে কয়টি অংক ব্যবহৃত হয়?|১|২|৮|১০|1",
    ]
    for i in range(11, 41):
        ict_q.append(f"IP Address এর IPv4 ভার্সন কত বিটের? (প্রশ্ন নং {i})|16|32|64|128|1")

    with open('d:/carrom/lib/data/quiz_data.dart', 'w', encoding='utf-8') as f:
        f.write("import '../models/question_model.dart';\n\n")
        f.write("class QuizData {\n")
        f.write("  static List<Question> getQuestions(String subject) {\n")
        f.write("    List<Question> questions = [];\n\n")
        
        f.write("    if (subject == 'Math') {\n")
        f.write("      questions = [\n")
        for q in math_q:
            parts = q.split('|')
            f.write(f"        Question(text: '{parts[0]}', options: ['{parts[1]}', '{parts[2]}', '{parts[3]}', '{parts[4]}'], correctOptionIndex: {parts[5]}),\n")
        f.write("      ];\n")
        f.write("    } else if (subject == 'Physics') {\n")
        f.write("      questions = [\n")
        for q in physics_q:
            parts = q.split('|')
            f.write(f"        Question(text: '{parts[0]}', options: ['{parts[1]}', '{parts[2]}', '{parts[3]}', '{parts[4]}'], correctOptionIndex: {parts[5]}),\n")
        f.write("      ];\n")
        f.write("    } else if (subject == 'ICT') {\n")
        f.write("      questions = [\n")
        for q in ict_q:
            parts = q.split('|')
            f.write(f"        Question(text: '{parts[0]}', options: ['{parts[1]}', '{parts[2]}', '{parts[3]}', '{parts[4]}'], correctOptionIndex: {parts[5]}),\n")
        f.write("      ];\n")
        f.write("    }\n\n")
        
        f.write("    questions.shuffle();\n")
        f.write("    return questions;\n")
        f.write("  }\n")
        f.write("}\n")

if __name__ == '__main__':
    generate_dart_file()
