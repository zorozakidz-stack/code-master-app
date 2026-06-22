import json, os, random

CURRICULUM = r'C:\Users\HP\Desktop\flutter\DZALG\assets\data\curriculum'

COURSES = {
    'agile': 'Agile',
    'ai': 'الذكاء الاصطناعي',
    'angular': 'Angular',
    'api_development': 'تطوير API',
    'automation': 'الأتمتة',
    'aws': 'AWS',
    'azure': 'Azure',
    'blockchain': 'Blockchain',
    'cloud': 'الحوسبة السحابية',
    'cpp': 'C++',
    'csharp': 'C#',
    'cybersecurity': 'الأمن السيبراني',
    'dart': 'Dart',
    'database_admin': 'إدارة قواعد البيانات',
    'data_science': 'علم البيانات',
    'deep_learning': 'التعلم العميق',
    'devops': 'DevOps',
    'docker': 'Docker',
    'flutter_advanced': 'Flutter متقدم',
    'gcp': 'GCP',
    'git': 'Git',
    'go': 'Go',
    'html_css': 'HTML & CSS',
    'iot': 'IoT',
    'java': 'Java',
    'javascript': 'JavaScript',
    'kali_linux': 'Kali Linux',
    'kotlin': 'Kotlin',
    'kubernetes': 'Kubernetes',
    'linux_admin': 'إدارة لينكس',
    'machine_learning': 'التعلم الآلي',
    'microservices': 'Microservices',
    'mobile_development': 'تطوير تطبيقات الجوال',
    'networking': 'الشبكات',
    'nodejs': 'Node.js',
    'php': 'PHP',
    'python': 'Python',
    'react': 'React',
    'react_native': 'React Native',
    'robotics': 'الروبوتات',
    'ruby': 'Ruby',
    'rust': 'Rust',
    'software_testing': 'اختبار البرمجيات',
    'sql': 'SQL',
    'swift': 'Swift',
    'system_design': 'تصميم الأنظمة',
    'typescript': 'TypeScript',
    'vue': 'Vue.js',
}

TOPICS = {
    'agile': ['سكروم', 'Kanban', 'سباقات', 'قصص المستخدم', 'التخطيط', 'المراجعة', 'الأثر رجعي', 'القيادة', 'التعاون', 'التسليم المستمر'],
    'ai': ['الذكاء الاصطناعي', 'البحث', 'الخوارزميات الجينية', 'المنطق الضبابي', 'الشبكات العصبية', 'الخبير', 'الاستدلال', 'التخطيط', 'الرؤية الحاسوبية', 'معالجة اللغة'],
    'angular': ['المكونات', 'الخدمات', 'الحقن', 'التوجيه', 'النماذج', 'HTTP', 'الأنابيب', 'الدوال', 'الاختبار', 'الأداء'],
    'api_development': ['REST', 'GraphQL', 'JSON', 'HTTP', 'المصادقة', 'التوثيق', 'الاختبار', 'الإصدارات', 'الأمان', 'التخزين'],
    'automation': ['السيلينيوم', 'الاختبار', 'النصوص', 'الجدولة', 'التقارير', 'البيانات', 'التكامل', 'المراقبة', 'التحذيرات', 'السحابة'],
    'aws': ['EC2', 'S3', 'Lambda', 'DynamoDB', 'RDS', 'CloudFront', 'Route53', 'CloudFormation', 'IAM', 'CloudWatch'],
    'azure': ['VMs', 'Blob', 'Functions', 'CosmosDB', 'SQL', 'CDN', 'DNS', 'ARM', 'AD', 'Monitor'],
    'blockchain': ['بلوكتشين', 'إيثيريوم', 'العقود الذكية', 'Solidity', 'Web3', 'التعدين', 'اللامركزية', 'العملات الرقمية', 'NFT', 'DeFi'],
    'cloud': ['السحابة', 'IaaS', 'PaaS', 'SaaS', 'المحاكاة', 'التخزين', 'الشبكات', 'الأمان', 'المراقبة', 'التكلفة'],
    'cpp': ['المتغيرات', 'الدوال', 'المصفوفات', 'المؤشرات', 'الكلاسات', 'الوراثة', 'تعدد الأشكال', 'القالب', 'STL', 'الذاكرة'],
    'csharp': ['المتغيرات', 'الدوال', 'المصفوفات', 'الكلاسات', 'الوراثة', 'الواجهات', 'LINQ', 'async', 'ASP.NET', 'Entity'],
    'cybersecurity': ['الهندسة الاجتماعية', 'التشفير', 'اختبار الاختراق', 'جدران الحماية', 'IDS', 'تحليل الثغرات', 'البرمجيات الخبيثة', 'الأمن الشبكي', 'الاستجابة', 'الوعي'],
    'dart': ['المتغيرات', 'الدوال', 'المجموعات', 'الكلاسات', 'الوراثة', 'المزج', 'async', 'Streams', 'Isolates', 'المكتبات'],
    'database_admin': ['SQL', 'MySQL', 'PostgreSQL', 'MongoDB', 'الفهرسة', 'النسخ', 'الأمان', 'الضبط', 'المراقبة', 'التخزين'],
    'data_science': ['البيانات', 'الإحصاء', 'التصور', 'Pandas', 'NumPy', 'Matplotlib', 'Scikit-learn', 'Jupyter', 'التنظيف', 'التحليل'],
    'deep_learning': ['الشبكات', 'CNN', 'RNN', 'LSTM', 'Transformer', 'TensorFlow', 'PyTorch', 'التجميع', 'التدريب', 'النشر'],
    'devops': ['التكامل', 'التسليم', 'Docker', 'Kubernetes', 'Jenkins', 'Git', 'المراقبة', 'السحابة', 'IaC', 'الأمان'],
    'docker': ['الحاويات', 'الصور', 'Dockerfile', 'الحجم', 'الشبكات', 'التأليف', 'السجل', 'Swarm', 'الأمان', 'المراقبة'],
    'flutter_advanced': ['Provider', 'Bloc', 'Isolates', 'الرسوم', 'الرسوم المتحركة', 'منصة', 'إشعارات', 'قاعدة بيانات', 'الأداء', 'النشر'],
    'gcp': ['Compute', 'Storage', 'Functions', 'Firestore', 'BigQuery', 'CDN', 'DNS', 'Deployment', 'IAM', 'Monitoring'],
    'git': ['الأساسيات', 'الفروع', 'الدمج', 'الرجوع', 'GitHub', 'الطلب', 'التعاون', 'العملات', 'Hook', 'CI/CD'],
    'go': ['المتغيرات', 'الدوال', 'الهياكل', 'الواجهات', 'Goroutines', 'القنوات', 'الحزم', 'الاختبار', 'HTTP', 'الملفات'],
    'html_css': ['HTML', 'CSS', 'Flexbox', 'Grid', 'الاستجابة', 'الحركة', 'النماذج', 'SVG', 'Canvas', 'الأداء'],
    'iot': ['المتحكمات', 'الحساسات', 'المشغلات', 'الاتصال', 'WiFi', 'Bluetooth', 'MQTT', 'السحابة', 'البيانات', 'الأمان'],
    'java': ['المتغيرات', 'الدوال', 'المصفوفات', 'الكلاسات', 'الوراثة', 'الواجهات', 'الاستثناءات', 'Collections', 'Streams', 'JDBC'],
    'javascript': ['المتغيرات', 'الدوال', 'المصفوفات', 'الكائنات', 'DOM', 'الأحداث', 'ES6', 'async', 'HTTP', 'الأطر'],
    'kali_linux': ['التثبيت', 'الأوامر', 'Nmap', 'Metasploit', 'Wireshark', 'Burp Suite', 'John', 'Hydra', 'Airckrack', 'التقارير'],
    'kotlin': ['المتغيرات', 'الدوال', 'الكلاسات', 'الوراثة', 'Coroutines', 'Flow', 'Compose', 'الأمان', 'الاختبار', 'Android'],
    'kubernetes': ['القرون', 'الخدمات', 'النشر', 'الإعدادات', 'الأحجام', 'الشبكات', 'الأمان', 'المراقبة', 'التوسع', 'Helm'],
    'linux_admin': ['الأوامر', 'الملفات', 'المستخدمين', 'الصلاحيات', 'العمليات', 'الشبكات', 'المخازن', 'الأمان', 'الأتمتة', 'المراقبة'],
    'machine_learning': ['الانحدار', 'التصنيف', 'التجميع', 'التعلم', 'الميزات', 'النماذج', 'التقييم', 'التوزيع', 'الغابة', 'SVM'],
    'microservices': ['الخدمات', 'API', 'الاتصال', 'اكتشاف', 'البوابة', 'التجمع', 'المراقبة', 'السجلات', 'الأمان', 'النشر'],
    'mobile_development': ['Android', 'iOS', 'Flutter', 'React Native', 'الواجهة', 'البيانات', 'الشبكات', 'الإشعارات', 'الخرائط', 'النشر'],
    'networking': ['OSI', 'TCP/IP', 'IP', 'التوجيه', 'التحويل', 'DNS', 'DHCP', 'VPN', 'الأمان', 'Wireshark'],
    'nodejs': ['الأساسيات', 'الوحدات', 'Express', 'قواعد البيانات', 'المصادقة', 'API', 'Socket.io', 'الأداء', 'الاختبار', 'النشر'],
    'php': ['المتغيرات', 'الدوال', 'المصفوفات', 'الكلاسات', 'PDO', 'Laravel', 'WordPress', 'الأمان', 'API', 'الاختبار'],
    'python': ['المتغيرات', 'الدوال', 'القوائم', 'القواميس', 'الحلقات', 'الكلاسات', 'الملفات', 'الاستثناءات', 'NumPy', 'Pandas'],
    'react': ['JSX', 'المكونات', 'الحالة', 'الخاصية', 'الخطافات', 'التوجيه', 'Redux', 'Context', 'HTTP', 'الاختبار'],
    'react_native': ['المكونات', 'التنقل', 'الحالة', 'API', 'التخزين', 'الإشعارات', 'الخرائط', 'الكاميرا', 'الأداء', 'النشر'],
    'robotics': ['المتحكمات', 'Arduino', 'Raspberry Pi', 'الحساسات', 'المحركات', 'ROS', 'الذكاء', 'الرؤية', 'التحكم', 'التوازي'],
    'ruby': ['المتغيرات', 'الدوال', 'المصفوفات', 'الكلاسات', 'Rails', 'ActiveRecord', 'التوجيه', 'MVC', 'API', 'الاختبار'],
    'rust': ['المتغيرات', 'الدوال', 'الملكية', 'المراجع', 'الهياكل', 'التعدادات', 'الأخطاء', 'الأدوية', 'الاختبارات', 'Cargo'],
    'software_testing': ['الوحدة', 'التكامل', 'النظام', 'الأداء', 'Selenium', 'JUnit', 'Pytest', 'Cypress', 'Jest', 'Mocha'],
    'sql': ['SELECT', 'WHERE', 'JOIN', 'GROUP BY', 'HAVING', 'الاستعلامات', 'الفهارس', 'المشاهدات', 'الإجراءات', 'المحفزات'],
    'swift': ['المتغيرات', 'الدوال', 'الهياكل', 'الكلاسات', 'البروتوكولات', 'Closures', 'async', 'SwiftUI', 'UIKit', 'CoreData'],
    'system_design': ['المتطلبات', 'المقياس', 'قاعدة البيانات', 'التخزين', 'ال CDN', 'التوازن', 'ذاكرة', 'المراقبة', 'الأمان', 'التكلفة'],
    'typescript': ['الأنواع', 'الواجهات', 'الدوال', 'العامة', 'الكلاسات', 'الأنواع المتقدمة', 'الوحدة', 'الأدوات', 'Angular', 'React'],
    'vue': ['القالب', 'المكونات', 'الخاصية', 'Composition', 'التوجيه', 'Vuex', 'Pinia', 'HTTP', 'النماذج', 'الاختبار'],
}

def generate_course(course_id, course_name, topics):
    lessons = []
    for i in range(1, 61):
        topic = topics[(i - 1) % len(topics)]
        lesson_num = f"{i}"
        lesson = {
            "id": f"{course_id}-{i}",
            "title": f"{course_name}: {topic} - الجزء {lesson_num}",
            "description": f"تعلم {topic} في {course_name} بشكل احترافي. هذا الدرس يغطي أهم المفاهيم والتطبيقات العملية.",
            "content": f"مرحباً بك في درس {topic} في {course_name}. في هذا الدرس سنتعلم كل ما تحتاج معرفته عن {topic}. سنبدأ بالمفاهيم الأساسية ثم ننتقل إلى التطبيقات العملية. ستحتاج إلى متابعة الأمثلة والتطبيقات لتحقيق أقصى استفادة. تأكد من تطبيق كل مثال بنفسك.",
            "code_example": f"# مثال تطبيقي لـ {topic} في {course_name}\nprint('Hello from {course_name} - {topic}!')",
            "order_number": i,
            "duration_minutes": 15 + (i % 10),
            "xp_reward": 20 + (i % 20),
            "is_completed": False,
            "is_new": True,
            "created_at": "2026-06-13T00:00:00.000Z",
            "exercises": [
                {
                    "id": f"ex-{course_id}-{i}-1",
                    "title": f"تمرين أساسي: {topic}",
                    "description": f"قم بتطبيق ما تعلمته عن {topic} في {course_name}. اكتب كوداً يطبع رسالة ترحيبية.",
                    "instructions": f"قم بتطبيق ما تعلمته عن {topic} في {course_name}. اكتب كوداً بسيطاً يوضح فهمك للمفاهيم الأساسية.",
                    "initial_code": "# اكتب كودك هنا\nprint('Hello')",
                    "expected_output": "Hello",
                    "hint": f"استخدم الأمر print() مع النص المناسب عن {topic}",
                    "solution_hint": f"استخدم الأمر print() مع النص المناسب عن {topic}",
                    "xp_reward": 20,
                    "difficulty": "مبتدئ"
                },
                {
                    "id": f"ex-{course_id}-{i}-2",
                    "title": f"تمرين متوسط: {topic}",
                    "description": f"حل التمرين الثاني حول {topic} في {course_name}. حاول استخدام المتغيرات.",
                    "instructions": f"حل التمرين الثاني حول {topic} في {course_name}. حاول استخدام الطرق المختلفة التي تعلمتها.",
                    "initial_code": f"# اكتب كود {course_name} هنا\nx = 10\nprint(x)",
                    "expected_output": "10",
                    "hint": f"استخدم المتغيرات وأنشئ متغيراً يحمل قيمة عن {topic}",
                    "solution_hint": f"استخدم المتغيرات وأنشئ متغيراً يحمل قيمة عن {topic}",
                    "xp_reward": 25,
                    "difficulty": "متوسط"
                },
                {
                    "id": f"ex-{course_id}-{i}-3",
                    "title": f"تمرين متقدم: {topic}",
                    "description": f"تمرين متقدم: استخدم الدوال والمفاهيم المتقدمة لـ {topic}.",
                    "instructions": f"تمرين متقدم: قم ببناء تطبيق صغير يستخدم مفاهيم {topic} في {course_name}.",
                    "initial_code": f"# تمرين متقدم\n# قم بكتابة دالة بسيطة\ndef my_function():\n    return '{course_name} - {topic}'\nprint(my_function())",
                    "expected_output": f"{course_name} - {topic}",
                    "hint": f"تأكد من استخدام الدالة def بشكل صحيح مع return",
                    "solution_hint": f"تأكد من استخدام الدالة def بشكل صحيح مع return",
                    "xp_reward": 30,
                    "difficulty": "متقدم"
                }
            ],
            "quiz": {
                "question": f"في {course_name}، أي من التالي يتعلق بمفهوم {topic}؟",
                "options": [
                    f"تطبيق {topic} في {course_name}",
                    f"تجاهل {topic} في {course_name}",
                    f"إزالة {topic} من {course_name}",
                    f"لا شيء مما ذكر"
                ],
                "correct": 0,
                "explanation": f"مفهوم {topic} هو أحد المفاهيم الأساسية في {course_name} وله تطبيقات عديدة."
            },
            "external_resources": [
                {"url": "https://www.google.com", "title": f"مصادر إضافية عن {topic}"}
            ]
        }
        lessons.append(lesson)
    return {"lessons": lessons}


if __name__ == '__main__':
    for course_id in sorted(COURSES.keys()):
        filepath = os.path.join(CURRICULUM, f'{course_id}_course.json')
        
        # Check if file already has lessons
        if os.path.exists(filepath):
            try:
                with open(filepath, 'r', encoding='utf-8') as f:
                    existing = json.load(f)
                existing_lessons = existing.get('lessons', [])
                if len(existing_lessons) >= 60:
                    print(f"SKIP {course_id}: already has {len(existing_lessons)} lessons")
                    continue
            except:
                pass
        
        course_name = COURSES[course_id]
        topics = TOPICS.get(course_id, [course_name])
        data = generate_course(course_id, course_name, topics)
        with open(filepath, 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"OK   {course_id}: 60 lessons generated")
    
    print("\nDone! All courses generated.")
