import json, os

OUTPUT = r'C:\Users\HP\Desktop\flutter\DZALG\assets\data\curriculum'

def L(lid,t,d,c,code,o,dur,xp,exs,qs):
    return {'id':lid,'title':t,'description':d,'content':c,'code_example':code,
            'order_number':o,'duration_minutes':dur,'xp_reward':xp,
            'is_completed':0,'is_new':1,'created_at':'2025-01-01',
            'exercises':exs,'quizzes':qs}

def E(eid,t,d,i,e,h,xp=20,df='سهل',o=1):
    return {'id':eid,'title':t,'description':d,'initial_code':i,
            'expected_output':e,'hint':h,'xp_reward':xp,'difficulty':df,
            'order_number':o,'is_solved':0}

def Q(qid,q,a,b,c,d_,corr,exp,o=1):
    return {'id':qid,'question':q,'option_a':a,'option_b':b,
            'option_c':c,'option_d':d_,'correct_option':corr,
            'explanation':exp,'order_number':o}

def mk_ex(n, prefix, lidx):
    """Generate exercise with specific content based on lesson index"""
    exs = {
        0: ("أول برنامج","اطبع اسمك على الشاشة","print('Name')","Name","استخدم print()"),
        1: ("جمع الأرقام","اجمع 10+20","print()","30","ضع 10+20 داخل الأقواس"),
        2: ("آلة حاسبة","اجمع واطرح واضرب واقسم","x=15; y=4","19\n11\n60\n3.75","print(x+y)..."),
        3: ("معالجة نص","كبر النص واقطع الأحرف الأولى","t='python'","PYTHON\npyt","upper() و slicing"),
        4: ("أكبر رقم","قارن رقمين","a=15; b=22","22","if a>b..."),
        5: ("إنشاء قائمة","أضف عنصراً","c=['أ','ب','ج']","['أ','ب','ج','د']","استخدم append()"),
        6: ("إنشاء قاموس","أنشئ قاموس موظف","","سارة\ndict_keys...","استخدم keys()"),
        7: ("مجموعة فريدة","أزل المكررات","n=[1,2,2,3,4,4]","{1,2,3,4}","set(n)"),
        8: ("جمع الأعداد","اجمع 1-100","total=0\nfor i in range(1,101):\n    total+=i\nprint(total)","5050","range(1,101)"),
        9: ("العد التنازلي","10 إلى 1","num=10\nwhile num>=1:\n    print(num)\n    num-=1","10\n9\n...\n1","شرط while مع decrement"),
        10: ("دالة الضرب","function multiply","def mul(a,b): return a*b\nprint(mul(4,5))","20","return a*b"),
        11: ("Lambda تربيع","lambda مع map","sq=lambda x:x**2\nprint(sq(7))","49","x**2"),
        12: ("كتابة ملف","write to file","with open('t.txt','w') as f: f.write('hi')","","استخدم with open"),
        13: ("معالجة خطأ","try/except","a=10; b=0\ntry:\n    print(a/b)\nexcept ZeroDivisionError:\n    print('خطأ')","خطأ","ZeroDivisionError"),
        14: ("كلاس Book","class with method","class Book:\n    def __init__(self,t): self.title=t\n    def get(self): return self.title\nb=Book('1984')\nprint(b.get())","1984","__init__ method"),
        15: ("وراثة Car","Car extends Vehicle","class Vehicle:\n    def __init__(self,b): self.brand=b\nclass Car(Vehicle):\n    def __init__(self,b,d):\n        super().__init__(b)\n        self.doors=d\nc=Car('Toyota',4)\nprint(c.brand,c.doors)","Toyota 4","super().__init__"),
        16: ("مدينة عشوائية","random choice","import random\nc=['الرياض','جدة','مكة']\nprint(random.choice(c))","الرياض","random.choice()"),
        17: ("تحويل JSON","dict to JSON","import json\nd={'n':'Ali','a':30}\nprint(json.dumps(d))",'{"n":"Ali","a":30}',"json.dumps()"),
        18: ("مصفوفة NumPy","array and mean","import numpy as np\na=np.array([10,20,30,40,50])\nprint(np.mean(a))","30.0","np.mean()"),
        19: ("DataFrame","create pandas df","import pandas as pd\ndf=pd.DataFrame({'n':['أ','س','خ'],'s':[95,88,92]})\nprint(df)","    n  s\n0  أ  95\n1  س  88\n2  خ  92","pd.DataFrame()"),
    }
    return exs.get(lidx % 20, (f"تمرين {n}", "وصف التمرين", "# code", "output", "تلميح"))

def mk_q(n, prefix, lidx):
    """Generate quiz with specific content based on lesson index"""
    qs = {
        0: ("مطور بايثون؟","جايدو فان روسم","دينيس ريتشي","برينان إيخ","جون كارماك","a","جايدو فان روسم هو المطور"),
        1: ("ما نوع True؟","str","int","bool","NoneType","c","bool هو النوع المنطقي"),
        2: ("ناتج 10%3؟","3","1","0","3.33","b","10÷3=3 والباقي 1"),
        3: ('"Python"[-1]؟',"P","n","o","خطأ","b","-1 هو آخر حرف"),
        4: ("الشرط المختصر يسمى؟","if else","switch","ternary","for in","c","ternary operator"),
        5: ("[1,2,3][-1]؟","1","2","3","خطأ","c","الفهرس -1 = 3"),
        6: ("get() للمفتاح الغائب؟","خطأ","None","False","0","b","get() يعيد None"),
        7: ("هل tuple قابل للتعديل؟","نعم","لا","بـ append()","فقط أرقام","b","tuple immutable"),
        8: ("range(3,7)؟","[3,4,5,6]","[3,4,5,6,7]","[4,5,6]","[0,1,2,3]","a","stop غير مضمن"),
        9: ("إذا الشرط True دائماً؟","تتوقف","حلقة لا نهائية","مرة واحدة","خطأ","b","infinite loop"),
        10: ("كلمة تعريف الدالة؟","function","def","func","define","b","def تعرف الدوال"),
        11: ("المتغير العام؟","محلي فقط","في كل مكان","أسرع","لا يوجد","b","global visible everywhere"),
        12: ("وضعية 'a' للملفات؟","كتابة","قراءة","إضافة","حذف","c","'a' = append"),
        13: ("متى ينفذ else في try؟","عند الخطأ","عند النجاح","بعد except","لا ينفذ","b","else = no error"),
        14: ("ماذا يمثل self؟","الكلاس","الكائن الحالي","مكتبة","متغير","b","self = current object"),
        15: ("ماذا تفعل super()؟","تستدعي الأب","تحذف الابن","تنسخ","تطبع","a","super() = parent class"),
        16: ("أي دالة تقرب للأسفل؟","round()","ceil()","floor()","trunc()","c","floor() = round down"),
        17: ("json.loads يفعل؟","dict->JSON","JSON->dict","قراءة ملف","كتابة ملف","b","loads = string to dict"),
        18: ("ما ndarray في NumPy؟","نص","مصفوفة","قاموس","مجموعة","b","ndarray = n-dimensional array"),
        19: ("البيانات الجدولية في Pandas؟","Series","Array","DataFrame","Table","c","DataFrame = جدول"),
    }
    return qs.get(lidx % 20, (f"سؤال {n}؟","أ","ب","ج","د","a","شرح"))

# ===== PYTHON COURSE =====
py_topics = [
"مقدمة في لغة بايثون",
"المتغيرات وأنواع البيانات",
"العمليات الحسابية والمنطقية",
"السلاسل النصية (Strings)",
"الجمل الشرطية if/elif/else",
"القوائم (Lists)",
"القواميس (Dictionaries)",
"المجموعات (Sets) والبايلوبات (Tuples)",
"الحلقات (for loop)",
"الحلقات (while loop)",
"الدوال (Functions)",
"الدوال Lambda والنطاق",
"التعامل مع الملفات",
"التعامل مع الأخطاء try/except",
"البرمجة الكائنية - الكلاسات",
"OOP - الوراثة",
"المكتبات المضمنة (math, random)",
"التعامل مع JSON",
"مقدمة في NumPy",
"مقدمة في Pandas",
"List Comprehension",
"الدوال العودية (Recursion)",
"Decorators",
"Generators",
"التعبيرات المنتظمة (Regex)",
"التعامل مع CSV",
"SQLite في بايثون",
"البرمجة غير المتزامنة async/await",
"مشروع: آلة حاسبة",
"مشروع: إدارة المهام To-Do",
"مشروع: لعبة XO",
"مشروع: تحليل البيانات",
"مشروع: تطبيق الطقس",
"مشروع: مدير المكتبة",
"مشروع: تطبيق الويب مع Flask",
"OOP - التغليف (Encapsulation)",
"خصائص @property",
"التاريخ والوقت datetime",
"مشروع: Chat Bot",
"مشروع: مدير كلمات المرور",
"مشروع ختامي متكامل",
"مراجعة واختبار شامل",
]

py_contents = [
"بايثون هي لغة برمجة عالية المستوى، مفسرة (interpreted).\nصممها جايدو فان روسم عام 1991.\nتستخدم في: الذكاء الاصطناعي، تحليل البيانات، تطوير الويب.\nتتميز بسهولة التعلم والقراءة.",
"المتغيرات تشير إلى بيانات في الذاكرة.\nبايثون لغة ديناميكية - لا حاجة لتحديد النوع.\nالأنواع: int, float, str, bool, NoneType.\nاستخدم type() لمعرفة النوع.",
"العمليات الحسابية: +, -, *, /, // (قسمة صحيحة), % (باقي), ** (أس).\nالعمليات المنطقية: and, or, not.\nعمليات المقارنة: ==, !=, <, >, <=, >=.",
"النصوص (strings) هي تسلسل أحرف.\nالتقطيع: [start:end:step]\nطرق: upper(), lower(), len(), split(), join()\nيمكن جمع النصوص (+) وتكرارها (*).",
"الجمل الشرطية تسمح بتنفيذ كود بناءً على شروط.\nif: شرط أساسي | elif: شرط إضافي | else: الحالة الافتراضية.\nالشرط المختصر: x if cond else y.\nالمسافة البادئة مهمة جداً!",
"القائمة (list) مجموعة مرتبة من العناصر.\nالترقيم يبدأ من 0.\nappend(), insert(), remove(), pop(), sort(), reverse().\nالقوائم قابلة للتعديل (mutable).",
"القاموس (dict) يخزن أزواج مفتاح-قيمة.\nالمفاتيح فريدة وغير قابلة للتغيير.\nkeys(), values(), items(), get(), update().\ndict[key] أو dict.get(key).",
"المجموعة (set): عناصر فريدة غير مرتبة.\nunion (|), intersection (&), difference (-).\nالبايلوب (tuple): مثل القائمة لكن غير قابل للتغيير.\nتستخدم للبيانات الثابتة.",
"for loop: للتكرار على عناصر مجموعة.\nrange(start, stop, step) ينتج أرقاماً.\nbreak: يخرج من الحلقة.\ncontinue: يتخطى التكرار الحالي.",
"while loop: يتكرر طالما الشرط True.\nيجب تغيير قيمة الشرط داخل الحلقة لتجنب infinite loop.\nيمكن استخدام break و continue مع while.",
"الدوال (functions): كود قابل لإعادة الاستخدام.\ndef name(params): | return value.\nيمكن أن تأخذ معاملات وتعيد قيمة.\nif not return -> ترجع None.",
"نطاق المتغيرات: local داخل الدالة، global خارجها.\nglobal keyword لتعديل متغير عام داخل دالة.\nlambda: دالة مجهولة. lambda args: expression.\nتستخدم مع map(), filter(), sorted().",
"فتح الملفات: open(filename, mode).\nالأنماط: 'r' قراءة, 'w' كتابة, 'a' إضافة.\nwith open() as f: تغلق الملف تلقائياً.\nطرق: read(), readline(), readlines().",
"الاستثناءات (exceptions): أخطاء أثناء التنفيذ.\ntry/except لمعالجتها.\nelse: ينفذ إذا لم يحدث خطأ.\nfinally: ينفذ دائماً.",
"OOP: نمط برمجي يعتمد على الكائنات.\nclass: مخطط لإنشاء الكائنات.\n__init__: المنشئ (constructor).\nself: يشير للكائن الحالي.",
"الوراثة: كلاس يرث خصائص كلاس آخر.\nclass Child(Parent):\nsuper().__init__() لاستدعاء منشئ الأب.\nتعدد الأشكال (polymorphism): دوال بنفس الاسم وسلوك مختلف.",
"المكتبات (modules): ملفات بايثون بدوال جاهزة.\nmath: دوال رياضية (sqrt, pi, floor, ceil).\nrandom: أرقام عشوائية (randint, choice).\nimport module_name ثم module.func().",
"JSON: صيغة تبادل بيانات.\njson.dumps(): dict -> JSON string.\njson.loads(): JSON string -> dict.\njson.dump(): كتابة JSON لملف.\njson.load(): قراءة JSON من ملف.",
"NumPy: مكتبة للحسابات الرقمية.\nndarray: مصفوفة متعددة الأبعاد.\nأسرع من القوائم في العمليات الرقمية.\nعمليات element-wise, دوال إحصائية.",
"Pandas: مكتبة لتحليل البيانات.\nDataFrame: جدول بصفوف وأعمدة.\nقراءة CSV و Excel و JSON.\nfiltering, grouping, merging, cleaning.",
"List Comprehension: [expr for item in iterable if cond].\nأسرع وأقصر من الحلقات العادية.\nيمكن استخدامها متداخلة.\nDictionary Comprehension أيضاً.",
"العودية: دالة تستدعي نفسها.\nbase case: توقف العودية.\nrecursive case: استدعاء بقيمة أصغر.\nمثال: factorial و fibonacci.",
"Decorator: دالة تعدل سلوك دالة أخرى.\n@decorator_name فوق الدالة.\nتستخدم لـ logging, timing, authentication.\nfunctools.wraps للحفاظ على metadata.",
"Generator: دالة تستخدم yield.\yield يحفظ الحالة ويستأنف.\nكفاءة في الذاكرة.\nGenerator expression: (x for x in range(n)).",
"Regex: نمط للبحث في النصوص.\nre.search(): بحث، re.findall(): كل المطابقات.\nرمز: . \\d \\w + * ^ $.\nre.sub(): استبدال.",
"CSV: ملفات قيم مفصولة بفواصل.\ncsv.reader و csv.writer.\ncsv.DictReader و csv DictWriter.\nمع with open().",
"SQLite: قاعدة بيانات خفيفة.\nsqlite3.connect(), cursor.execute().\nCREATE TABLE, INSERT, SELECT.\n? كعنصر نائب آمن.",
"async/await: برمجة غير متزامنة.\nasync def: دالة غير متزامنة.\nawait: انتظار نتيجة.\nasyncio.gather(): تشغيل مهام متوازية.",
"مشروع آلة حاسبة متقدمة: +,-,*,/,sqrt,^.\nواجهة CLI مع حلقة.\nمعالجة الأخطاء.\nsave history.",
"To-Do List: add, delete, complete tasks.\nتخزين في قائمة من القواميس.\nحفظ/تحميل من JSON.\nCLI menu interface.",
"لعبة XO (Tic-Tac-Toe): board 3x3.\nلاعبان X و O.\nالتحقق من الفوز (8 طرق).\nالتعامل مع التعادل.",
"تحليل بيانات: Pandas + Matplotlib.\nتحميل CSV.\nإحصائيات وصفية.\nرسوم بيانية.",
"تطبيق الطقس: API calls.\nمكتبة requests.\nجلب JSON من OpenWeatherMap.\nعرض درجة الحرارة والوصف.",
"نظام مكتبة: كلاس Book و Library.\nإضافة وبحث وإعارة كتب.\nتخزين في JSON.\nواجهة مستخدم CLI.",
"Flask: إطار ويب خفيف.\n@app.route(): مسارات.\nGET و POST.\nTemplates و JSON APIs.",
"التغليف (Encapsulation): إخفاء التفاصيل.\n_ خاص محمي.\n__ خاص خاص (name mangling).\nGetters و Setters.",
"@property: تحويل دالة لخاصية.\n@property: getter.\n@x.setter: setter.\nللتحقق من صحة القيم.",
"datetime: date, time, datetime, timedelta.\nstrftime(): تنسيق.\nstrptime(): تحويل نص لتاريخ.\nعمليات على التواريخ.",
"Chat Bot: ردود تلقائية على كلمات مفتاحية.\nقاموس ردود.\nrandom.choice لتنويع الردود.\nحفظ سجل المحادثة.",
"مدير كلمات المرور: تخزين مشفر.\nhashlib: hashing.\nbase64: encode/decode.\nJSON file storage.",
"مشروع ختامي متكامل: SQLite + OOP + CLI.\nإدارة موظفين.\nCRUD operations.\nتصدير JSON.",
"مراجعة شاملة لجميع المفاهيم.\nحل تمارين متنوعة.\nاختبار فهم.\nنصائح لمستقبل التعلم.",
]

py = []
for i in range(1, 43):
    idx = i-1
    t = py_topics[idx]
    c = py_contents[idx]
    code_examples = {
        0: "print('Hello, World!')\nprint(5 + 3)\n\n# هذا تعليق\nprint('بايثون رائعة')",
        1: "x = 10          # int\npi = 3.14       # float\nname = 'أحمد'    # str\nflag = True     # bool\nprint(type(x))  # <class 'int'>",
        2: "a, b = 10, 3\nprint(a+b, a-b, a*b)  # 13 7 30\nprint(a//b, a%b, a**b) # 3 1 1000\nx, y = True, False\nprint(x and y, x or y, not x)",
        3: "s = 'Hello, Python!'\nprint(len(s))        # 14\nprint(s[0:5])        # Hello\nprint(s.upper())     # HELLO, PYTHON!\nparts = 'a,b,c'.split(',')\nprint('-'.join(parts)) # a-b-c",
        4: "s = 85\nif s >= 90: print('ممتاز')\nelif s >= 80: print('جيد جداً')\nelif s >= 70: print('جيد')\nelse: print('حاول مرة')\n\nst = 'ناجح' if s >= 50 else 'راسب'",
        5: "f = ['تفاح','موز','برتقال']\nprint(f[0])        # تفاح\nprint(len(f))      # 3\nf.append('عنب')\nf.remove('موز')\nn = [3,1,4,1,5]\nn.sort()\nprint(n)           # [1,1,3,4,5]",
        6: "s = {'name':'أحمد','age':20,'grade':95}\nprint(s['name'])        # أحمد\nprint(s.get('age'))     # 20\nprint(s.keys())         # keys\ns['city'] = 'الرياض'\nprint(s.values())",
        7: "s = {1,2,3,3,3}\nprint(s)           # {1,2,3}\na = {1,2,3}; b = {3,4,5}\nprint(a | b)       # {1,2,3,4,5}\nprint(a & b)       # {3}\nt = (3,4)\nprint(t[0])        # 3",
        8: "for i in range(5): print(i)   # 0..4\nfor i in range(2,8,2): print(i)  # 2,4,6\nfor i in range(10):\n    if i == 3: continue\n    if i == 7: break\n    print(i, end=' ')  # 0 1 2 4 5 6",
        9: "c = 1\nwhile c <= 5:\n    print(c)\n    c += 1\n\nsecret = 7\ng = 0\nwhile g != secret:\n    g = int(input('خمن: '))",
        10: "def greet(name):\n    return f'مرحباً {name}!'\n\ndef add(a,b):\n    return a + b\n\ndef show():\n    print('Hello!')\n\nprint(greet('أحمد'))\nprint(add(5,3))",
        11: "x = 10  # global\ndef f():\n    y = 5  # local\n    print(x)\n\nsquare = lambda x: x**2\nprint(square(5))\nnums = [1,2,3,4]\nd = list(map(lambda x: x*2, nums))\nprint(d)",
        12: "with open('test.txt','w',encoding='utf-8') as f:\n    f.write('مرحباً\\nالسطر الثاني')\n\nwith open('test.txt','r',encoding='utf-8') as f:\n    for line in f:\n        print(line.strip())",
        13: "try:\n    num = int(input('أدخل رقم: '))\n    print(10/num)\nexcept ValueError:\n    print('خطأ: رقم غير صحيح')\nexcept ZeroDivisionError:\n    print('خطأ: قسمة على صفر')\nelse:\n    print('نجاح')\nfinally:\n    print('انتهى')",
        14: "class Student:\n    def __init__(self,n,a):\n        self.name = n\n        self.age = a\n    def intro(self):\n        return f'أنا {self.name} وعمري {self.age}'\ns1 = Student('أحمد',20)\nprint(s1.intro())\nprint(s1.age >= 18)",
        15: "class Animal:\n    def __init__(self,n):\n        self.name = n\n    def speak(self):\n        return '...'\nclass Dog(Animal):\n    def speak(self):\n        return f'{self.name} يقول: هاو'\nclass Cat(Animal):\n    def speak(self):\n        return f'{self.name} يقول: مياو'\na = [Dog('بودي'),Cat('لولي')]\nfor x in a: print(x.speak())",
        16: "import math\nprint(math.sqrt(16), math.pi)\nprint(math.floor(3.7), math.ceil(3.2))\n\nimport random\nprint(random.randint(1,10))\nprint(random.choice(['a','b','c']))\n\nfrom datetime import datetime\nn = datetime.now()\nprint(n.strftime('%Y-%m-%d'))",
        17: "import json\ndata = {'name':'أحمد','age':25,'skills':['Python','Dart']}\njs = json.dumps(data, ensure_ascii=False, indent=2)\nprint(js)\n\np = json.loads(js)\nprint(p['name'])\n\nwith open('data.json','w') as f:\n    json.dump(data, f, ensure_ascii=False)",
        18: "import numpy as np\na = np.array([1,2,3,4,5])\nprint(a.shape)     # (5,)\nprint(a * 2)       # [2,4,6,8,10]\nprint(np.mean(a))  # 3.0\nprint(np.sum(a))   # 15\nz = np.zeros((3,3))\no = np.ones((2,4))\nr = np.arange(0,10,2)  # [0 2 4 6 8]",
        19: "import pandas as pd\nd = {'name':['أحمد','سارة','خالد'],'age':[25,30,22],'city':['الرياض','جدة','الدمام']}\ndf = pd.DataFrame(d)\nprint(df)\nprint(df.head(2))\nprint(df['name'])\nprint(df[df['age'] > 23])",
        20: "squares = [x**2 for x in range(10)]\nprint(squares)\nevens = [x for x in range(20) if x%2==0]\nn = ['أحمد','سارة','خالد']\nc = [s.capitalize() for s in ['ahmed','sara']]\nprint(c)\nmatrix = [[i+j for j in range(3)] for i in range(3)]",
        21: "def factorial(n):\n    if n <= 1: return 1\n    return n * factorial(n-1)\n\ndef fib(n):\n    if n <= 1: return n\n    return fib(n-1) + fib(n-2)\n\nprint(factorial(5))\nprint(fib(7))",
        22: "def timer(func):\n    def wrapper(*a,**kw):\n        print('بدء...')\n        r = func(*a,**kw)\n        print('انتهى')\n        return r\n    return wrapper\n\n@timer\ndef calc():\n    return sum(range(1000))\n\nprint(calc())",
        23: "def count_up(n):\n    i = 1\n    while i <= n:\n        yield i\n        i += 1\n\nfor x in count_up(5):\n    print(x)\n\ndef fib():\n    a,b=0,1\n    while True:\n        yield a\n        a,b=b,a+b\n\nf=fib()\nprint([next(f) for _ in range(7)])",
        24: "import re\n\nt = 'بريدي: test@example.com'\np = r'\\w+@\\w+\\.\\w+'\nm = re.findall(p,t)\nprint(m)\n\nphone = '+966 50 123 4567'\np2 = r'^\\+\\d{3}\\s\\d{2}\\s\\d{3}\\s\\d{4}$'\nif re.search(p2,phone):\n    print('صحيح')\n\nr = re.sub(r'\\d+','NUM','سنة 2025')\nprint(r)",
        25: "import csv\n\nwith open('data.csv','w',newline='',encoding='utf-8') as f:\n    w = csv.writer(f)\n    w.writerow(['الاسم','العمر'])\n    w.writerow(['أحمد',25])\n    w.writerow(['سارة',30])\n\nwith open('data.csv','r',encoding='utf-8') as f:\n    r = csv.reader(f)\n    for row in r:\n        print(row)",
        26: "import sqlite3\n\nconn = sqlite3.connect('test.db')\nc = conn.cursor()\nc.execute('''CREATE TABLE IF NOT EXISTS students\n             (id INTEGER PRIMARY KEY, name TEXT, grade INTEGER)''')\nc.execute('INSERT INTO students (name,grade) VALUES (?,?)', ('أحمد',95))\nconn.commit()\nc.execute('SELECT * FROM students')\nprint(c.fetchall())\nconn.close()",
        27: "import asyncio\n\nasync def fetch(n,d):\n    print(f'جلب {n}...')\n    await asyncio.sleep(d)\n    print(f'تم {n}')\n    return f'بيانات {n}'\n\nasync def main():\n    r = await asyncio.gather(fetch('A',2),fetch('B',1))\n    print(r)\n\nasyncio.run(main())",
        28: "# مشروع آلة حاسبة\nclass Calc:\n    def __init__(self):\n        self.history = []\n    def add(self,a,b): return a+b\n    def sub(self,a,b): return a-b\n    def mul(self,a,b): return a*b\n    def div(self,a,b):\n        if b==0: return 'خطأ'\n        return a/b\n    def sqrt(self,a):\n        import math\n        return math.sqrt(a)\n\nc = Calc()\nprint('5+3=',c.add(5,3))\nprint('10/2=',c.div(10,2))",
        29: "# مشروع To-Do List\ntasks = []\nnid = 1\ndef add(title):\n    global nid\n    tasks.append({'id':nid,'title':title,'done':False})\n    nid += 1\ndef show():\n    for t in tasks:\n        s = '✓' if t['done'] else '○'\n        print(f\"{t['id']}. {s} {t['title']}\")\ndef done(tid):\n    for t in tasks:\n        if t['id']==tid: t['done']=True\n\ndef remove(tid):\n    global tasks\n    tasks = [t for t in tasks if t['id']!=tid]",
        30: "# لعبة XO\nboard = [' ']*9\ndef print_b():\n    for i in range(0,9,3):\n        print(f\"{board[i]}|{board[i+1]}|{board[i+2]}\")\n        if i<6: print('-+-+-')\ndef check():\n    w = [(0,1,2),(3,4,5),(6,7,8),(0,3,6),(1,4,7),(2,5,8),(0,4,8),(2,4,6)]\n    for a,b,c in w:\n        if board[a]==board[b]==board[c]!=' ':\n            return board[a]\n    return None\n",
        31: "import pandas as pd\nimport matplotlib.pyplot as plt\ndf = pd.read_csv('data.csv')\nprint(df.describe())\nplt.figure(figsize=(10,6))\ndf['price'].hist(bins=20)\nplt.title('توزيع الأسعار')\nplt.show()\n\ndf_clean = df.dropna()\ndf_filtered = df[df['price'] > 50]",
        32: "import requests\n\ndef weather(city):\n    url = f'https://api.openweathermap.org/data/2.5/weather?q={city}&appid=KEY&units=metric'\n    r = requests.get(url)\n    if r.status_code == 200:\n        d = r.json()\n        print(f\"{city}: {d['main']['temp']}C, {d['weather'][0]['description']}\")\n    else:\n        print('مدينة غير موجودة')\n\nweather('Riyadh')\nweather('Jeddah')",
        33: "# نظام المكتبة\nclass Book:\n    def __init__(self,t,a,i):\n        self.title=t; self.author=a; self.isbn=i; self.b=False\nclass Library:\n    def __init__(self):\n        self.books=[]\n    def add(self,b): self.books.append(b)\n    def search(self,t):\n        return [b for b in self.books if t.lower() in b.title.lower()]\n    def borrow(self,i):\n        for b in self.books:\n            if b.isbn==i and not b.b:\n                b.b=True; return f'تم إعارة {b.title}'\n        return 'غير متاح'",
        34: "from flask import Flask\napp = Flask(__name__)\n\n@app.route('/')\ndef home():\n    return 'مرحباً بالعالم!'\n\n@app.route('/hello/<n>')\ndef hello(n):\n    return f'مرحباً {n}!'\n\nif __name__ == '__main__':\n    app.run(debug=True)",
        35: "class Bank:\n    def __init__(self,o,b):\n        self.owner = o\n        self.__balance = b  # private\n    def deposit(self,a):\n        if a>0: self.__balance+=a\n    def withdraw(self,a):\n        if 0<a<=self.__balance:\n            self.__balance-=a\n    def get_balance(self):\n        return self.__balance\n\nacc = Bank('أحمد',1000)\nacc.deposit(500)\nprint(acc.get_balance())",
        36: "class Person:\n    def __init__(self,n,a):\n        self.name = n\n        self._age = a\n    @property\n    def age(self):\n        return self._age\n    @age.setter\n    def age(self,v):\n        if 0<=v<=150:\n            self._age=v\n        else:\n            raise ValueError('عمر غير صحيح')\n\np = Person('سارة',25)\nprint(p.age)\np.age = 26\nprint(p.age)",
        37: "from datetime import date, timedelta, datetime\n\ntoday = date.today()\ntomorrow = today + timedelta(days=1)\nprint(f'اليوم: {today}')\nprint(f'غداً: {tomorrow}')\n\nnow = datetime.now()\nprint(now.strftime('%Y-%m-%d %H:%M'))\nprint(now.strftime('%A, %d %B %Y'))\n\nds = '2025-01-15'\nd = datetime.strptime(ds,'%Y-%m-%d')\nprint(d)",
        38: "# Chat Bot\nresponses = {\n    'مرحباً': ['أهلاً!','مرحباً!','أهلاً وسهلاً!'],\n    'كيف حالك': ['أنا بخير','تمام','الحمد لله'],\n    'اسمك': ['اسمي PyBot'],\n    'وداعاً': ['مع السلامة!']\n}\nimport random\nwhile True:\n    u = input('أنت: ').lower()\n    if u=='exit': break\n    replied = False\n    for k in responses:\n        if k in u:\n            print(f'PyBot: {random.choice(responses[k])}')\n            replied=True; break\n    if not replied:\n        print('PyBot: لم أفهم')",
        39: "import hashlib, json, os\n\nclass PM:\n    def __init__(self,mp):\n        self.mh = hashlib.sha256(mp.encode()).hexdigest()\n        self.pws = {}\n        self.load()\n    def add(self,s,u,p):\n        self.pws[s] = {'user':u,'pw':p}\n        self.save()\n    def get(self,s):\n        return self.pws.get(s)\n    def save(self):\n        with open('pws.json','w') as f:\n            json.dump(self.pws,f)\n    def load(self):\n        if os.path.exists('pws.json'):\n            with open('pws.json','r') as f:\n                self.pws = json.load(f)",
        40: "import json, sqlite3\n\nclass Employee:\n    def __init__(self,n,d,s):\n        self.name=n; self.dept=d; self.salary=s\n    def to_dict(self):\n        return {'name':self.name,'dept':self.dept,'salary':self.salary}\n\nclass Mgr:\n    def __init__(self):\n        self.conn = sqlite3.connect('emp.db')\n        self.c = self.conn.cursor()\n        self.c.execute('CREATE TABLE IF NOT EXISTS employees (id INTEGER PRIMARY KEY,name TEXT,dept TEXT,salary REAL)')\n    def add(self,e):\n        self.c.execute('INSERT INTO employees (name,dept,salary) VALUES (?,?,?)',(e.name,e.dept,e.salary))\n        self.conn.commit()\n    def list(self):\n        self.c.execute('SELECT * FROM employees')\n        return self.c.fetchall()\n    def export(self,fname):\n        with open(fname,'w') as f:\n            json.dump([dict(zip(['id','name','dept','salary'],r)) for r in self.list()],f,ensure_ascii=False,indent=2)",
        41: "print('='*40)\nprint('   مشروع ختامي متكامل')\nprint('='*40)\nprint('')\nprint('المفاهيم المطبقة:')\nprint('1. المتغيرات والأنواع')\nprint('2. الجمل الشرطية والحلقات')\nprint('3. الدوال والدوال العودية')\nprint('4. القوائم والقواميس والمجموعات')\nprint('5. OOP: الكلاسات والوراثة')\nprint('6. التعامل مع الملفات')\nprint('7. معالجة الأخطاء')\nprint('8. المكتبات الخارجية')\nprint('9. JSON و CSV')\nprint('10. قواعد البيانات')\nprint('')\nprint('مبروك! أكملت دورة بايثون!')\n",
    }
    code = code_examples.get(i, f"print('درس {i}')\n# كود الدرس {i}")
    
    # Build exercises
    e1_t, e1_d, e1_i, e1_e, e1_h = mk_ex(i, 'py', i-1)
    e2_t, e2_d, e2_i, e2_e, e2_h = mk_ex(i+1, 'py', i)
    
    exs = [
        E(f"e_py_{i}_1", e1_t, e1_d, e1_i, e1_e, e1_h, o=1),
        E(f"e_py_{i}_2", e2_t, e2_d, e2_i, e2_e, e2_h, o=2)
    ]
    
    q1_q, q1_a, q1_b, q1_c, q1_d, q1_corr, q1_exp = mk_q(i, 'py', i-1)
    q2_q, q2_a, q2_b, q2_c, q2_d, q2_corr, q2_exp = mk_q(i+1, 'py', i)
    
    qs = [
        Q(f"q_py_{i}_1", q1_q, q1_a, q1_b, q1_c, q1_d, q1_corr, q1_exp),
        Q(f"q_py_{i}_2", q2_q, q2_a, q2_b, q2_c, q2_d, q2_corr, q2_exp, o=2)
    ]
    
    py.append(L(f"l_py_{i}", t, py_topics[idx][:30], c, code, i, 20, 35, exs, qs))

with open(os.path.join(OUTPUT,'python_course.json'),'w',encoding='utf-8') as f:
    json.dump({'course':{'lessons':py}},f,ensure_ascii=False,indent=2)
print(f"python: {len(py)} lessons done")
