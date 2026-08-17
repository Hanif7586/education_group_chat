import os
import re

base_dir = r"d:\carrom\lib"

mapping = {
    r"utils/constants.dart": "core/constants/constants.dart",
    r"screens/login_screen.dart": "features/auth/screens/login_screen.dart",
    r"screens/lock_screen.dart": "features/auth/screens/lock_screen.dart",
    r"providers/auth_provider.dart": "features/auth/providers/auth_provider.dart",
    r"screens/chat_screen.dart": "features/chat/screens/chat_screen.dart",
    r"models/message_model.dart": "features/chat/models/message_model.dart",
    r"providers/chat_provider.dart": "features/chat/providers/chat_provider.dart",
    r"screens/final_exam_screen.dart": "features/exam/screens/final_exam_screen.dart",
    r"screens/mcq_exam_screen.dart": "features/exam/screens/mcq_exam_screen.dart",
    r"screens/exam_result_screen.dart": "features/exam/screens/exam_result_screen.dart",
    r"screens/subject_selection_screen.dart": "features/exam/screens/subject_selection_screen.dart",
    r"models/question_model.dart": "features/exam/models/question_model.dart",
    r"data/quiz_data.dart": "features/exam/data/quiz_data.dart",
    r"screens/home_screen.dart": "features/home/screens/home_screen.dart",
    r"screens/settings_screen.dart": "features/settings/screens/settings_screen.dart",
    r"providers/settings_provider.dart": "features/settings/providers/settings_provider.dart",
}

for root, _, files in os.walk(base_dir):
    for file in files:
        if file.endswith(".dart"):
            path = os.path.join(root, file)
            with open(path, "r", encoding="utf-8") as f:
                content = f.read()
            
            new_content = content
            
            for old, new in mapping.items():
                pattern = r"import\s+['\"](?:(?:\.\./)*)" + re.escape(old) + r"['\"];"
                replacement = f"import 'package:carrom/{new}';"
                new_content = re.sub(pattern, replacement, new_content)
                
            if new_content != content:
                with open(path, "w", encoding="utf-8") as f:
                    f.write(new_content)
                print(f"Updated {path}")
